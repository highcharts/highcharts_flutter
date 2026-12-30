/* *
 *
 * Highcharts Flutter
 *
 * Copyright (c) 2023-2025, Highsoft AS
 *
 * License: www.highcharts.com/license
 *
 * */

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import ''
    if (dart.library.js_interop) 'package:highcharts_flutter_webwebview/webview_flutter_web.dart';

import 'highcharts_callback.dart';
import 'highcharts_helpers.dart';

class HighchartsView extends StatefulWidget {
  HighchartsView({
    super.key,
    this.body,
    this.debug = false,
    this.foot,
    this.gestureRecognizers,
    this.head,
    this.javaScriptModules = const [],
    this.keepAlive = true,
    this.scrollParentOnWheel = true,
    this.onError,
    this.onLoaded,
    this.onLoading,
    this.onMounted,
  }) {
    _stateBridge = _HighchartsViewStateBridge(this);
  }

  final String? body;

  final bool debug;

  final Map<String, List<HighchartsCallbackDart>> _events = {};

  final String? foot;

  /// Gestures that the embedded WebView should claim for itself, when it
  /// competes with other gesture recognizers like a parent [Scrollable],
  /// [PageView], or [GestureDetector].
  ///
  /// Without a claim the WebView on Android receives the touch events of a
  /// drag only after the finger got lifted, so that the tooltip can not follow
  /// the finger (#75).
  ///
  /// Defaults to [defaultGestureRecognizers]. Set to an empty set to let
  /// parent widgets win all contested gestures. The recognizers are applied
  /// when the WebView gets created.
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  /// Default gesture recognizers of the embedded WebView.
  ///
  /// On Android the WebView claims horizontal drags, so that the tooltip and
  /// crosshair follow the finger, while vertical drags remain available to
  /// scroll a parent widget. Other platforms do not claim gestures by default.
  static Set<Factory<OneSequenceGestureRecognizer>>
      get defaultGestureRecognizers {
    if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      return <Factory<OneSequenceGestureRecognizer>>{
        Factory<HorizontalDragGestureRecognizer>(() {
          final recognizer = HorizontalDragGestureRecognizer();
          final views = WidgetsBinding.instance.platformDispatcher.views;

          // Use the touch slop of the device like the recognizers of parent
          // widgets do. With the larger default slop a parent would always
          // claim a horizontal drag before the WebView.
          if (views.isNotEmpty) {
            recognizer.gestureSettings =
                DeviceGestureSettings.fromView(views.first);
          }

          return recognizer;
        }),
      };
    }
    return const <Factory<OneSequenceGestureRecognizer>>{};
  }

  final String? head;

  final List<String> javaScriptModules;

  final bool keepAlive;

  /// Whether to pass mouse-wheel/trackpad scroll deltas to the parent
  /// [Scrollable] instead of letting the embedded WebView consume them.
  final bool scrollParentOnWheel;

  final Widget Function(HighchartsView, Object?)? onError;

  final Function(HighchartsView)? onLoaded;

  final Widget Function(HighchartsView)? onLoading;

  final void Function(HighchartsView)? onMounted;

  late final _HighchartsViewStateBridge _stateBridge;

  WebViewController get webViewController {
    return _stateBridge.webViewController;
  }

  WebViewWidget get webView {
    return _stateBridge.webView;
  }

  @override
  State<HighchartsView> createState() {
    return _HighchartsViewState();
  }

  Future<void> off<T>(
      String javaScriptEvent, HighchartsCallbackDart<T>? callback) async {
    javaScriptEvent = javaScriptEvent.replaceAll('"', '');
    if (_events[javaScriptEvent] != null) {
      final callbacks = _events[javaScriptEvent]!;

      if (callback != null) {
        callbacks.remove(callback);
      }

      if (callback == null || callbacks.isEmpty) {
        await webViewController
            .runJavaScript('highcharts_flutter.off("$javaScriptEvent");');
        callbacks.clear();
        _events.remove(javaScriptEvent);
      }
    }
  }

  Future<void> on<T>(
      String javaScriptEvent, HighchartsCallbackDart<T> callback) async {
    javaScriptEvent = javaScriptEvent.replaceAll('"', '');
    if (_events[javaScriptEvent] == null) {
      _events[javaScriptEvent] = [];
    }

    _events[javaScriptEvent]!.add(callback);

    await webViewController
        .runJavaScript('highcharts_flutter.on("$javaScriptEvent");');
  }
}

class _HighchartsViewState extends State<HighchartsView>
    with AutomaticKeepAliveClientMixin {
  List<String> _assets = [];

  bool _disposed = false;

  List<String> _javaScriptModules = [];

  bool _prepared = false;

  late _HighchartsViewStateBridge _stateBridge;

  void _handleScrollDelta(double deltaX, double deltaY) {
    if (!widget.scrollParentOnWheel) {
      return;
    }

    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) {
      return;
    }

    final position = scrollable.position;
    final axisDirection = scrollable.widget.axisDirection;
    final delta = switch (axisDirection) {
      AxisDirection.up => -deltaY,
      AxisDirection.down => deltaY,
      AxisDirection.left => -deltaX,
      AxisDirection.right => deltaX,
    };

    if (delta == 0) {
      return;
    }

    final target = (position.pixels + delta)
        .clamp(position.minScrollExtent, position.maxScrollExtent);

    if (target == position.pixels) {
      return;
    }

    position.jumpTo(target.toDouble());
  }

  @override
  bool get wantKeepAlive {
    return widget.keepAlive;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_javaScriptModules.isEmpty) {
      try {
        HighchartsHelpers.loadAssets(
                List.from(widget.javaScriptModules.takeWhile((module) =>
                    module.startsWith(HighchartsHelpers.pathPattern))),
                assetBundle: DefaultAssetBundle.of(context))
            .then((loadedAssets) {
          if (!_disposed) {
            loadedAssets.addAll(widget.javaScriptModules.skipWhile(
                (module) => module.startsWith(HighchartsHelpers.pathPattern)));
            setState(() {
              _javaScriptModules = (loadedAssets.isEmpty
                      ? [''] // avoid endless rebuild on total fail
                      : loadedAssets // proceed with loaded assets
                  );
            });
          }
        });

        if (widget.onLoading != null) {
          return widget.onLoading!(widget);
        }

        return Container();
      } catch (error) {
        if (widget.onError != null) {
          return widget.onError!(widget, error);
        }

        throw error;
      }
    }

    if (_assets.isEmpty) {
      try {
        HighchartsHelpers.loadAssets([
          'packages/highcharts_flutter/assets/highcharts_flutter.js',
          'packages/highcharts_flutter/assets/highcharts_view.html',
        ], assetBundle: DefaultAssetBundle.of(context))
            .then((loadedAssets) {
          if (!_disposed) {
            setState(() {
              _assets = loadedAssets;
            });
          }
        });

        if (widget.onLoading != null) {
          return widget.onLoading!(widget);
        }

        return Container();
      } catch (error) {
        if (widget.onError != null) {
          return widget.onError!(widget, error);
        }

        throw error;
      }
    } else if (!_prepared) {
      try {
        (() async {
          final String bridge = _assets[0];
          final String html = _assets[1]
              .replaceAll('{HIGHCHARTS_VIEW_HEAD}', widget.head ?? '')
              .replaceAll(
                  '{HIGHCHARTS_VIEW_BODY}',
                  [
                    _javaScriptModules
                        .map(HighchartsHelpers.scriptTag)
                        .join('\n'),
                    widget.body ?? '',
                    HighchartsHelpers.scriptTag(bridge),
                  ].join('\n'))
              .replaceAll('{HIGHCHARTS_VIEW_FOOT}', widget.foot ?? '');

          await _stateBridge.webViewController.loadHtmlString(html);

          if (!_disposed) {
            setState(() {
              _prepared = true;
            });
          }
        })();

        if (widget.onLoading != null) {
          return widget.onLoading!(widget);
        }

        return Container();
      } catch (error) {
        if (widget.onError != null) {
          return widget.onError!(widget, error);
        }

        throw error;
      }
    }

    return _stateBridge.webView;
  }

  @override
  void dispose() {
    _disposed = true;
    _stateBridge.onScrollDelta = null;
    widget._stateBridge.onScrollDelta = null;
    widget._stateBridge.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(HighchartsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget._stateBridge.transfer(_stateBridge);
    widget._stateBridge.onScrollDelta = _handleScrollDelta;
  }

  @override
  void initState() {
    super.initState();
    _disposed = false;
    _stateBridge = widget._stateBridge;
    _stateBridge.onScrollDelta = _handleScrollDelta;
  }
}

/// Manages the exchange between state and widget for optimized rendering tasks.
/// The widget can be assigned to new states, while the state can be
/// assigned to new widgets.
class _HighchartsViewStateBridge {
  _HighchartsViewStateBridge(
    this.widget,
  );

  WebViewWidget? _webView;

  WebViewWidget get webView {
    if (_webView == null) {
      init();
    }
    return _webView!;
  }

  WebViewController? _webViewController;

  WebViewController get webViewController {
    if (_webViewController == null) {
      init();
    }
    return _webViewController!;
  }

  HighchartsView widget;

  void Function(double deltaX, double deltaY)? onScrollDelta;

  void dispose() {
    this._webView = null;
    this._webViewController = null;
  }

  void init() {
    HighchartsView widget = this.widget;
    PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      params = AndroidWebViewControllerCreationParams();
    } else if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams();
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _webViewController = WebViewController.fromPlatformCreationParams(params);

    if (webViewController.platform is WebKitWebViewController) {
      (webViewController.platform as WebKitWebViewController)
          .setInspectable(true);
    }

    if (webViewController.platform is AndroidWebViewController ||
        webViewController.platform is WebKitWebViewController) {
      webViewController
        ..setBackgroundColor(const Color(0x00000000))
        ..setJavaScriptMode(JavaScriptMode.unrestricted);
    }

    webViewController
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        if (widget.onMounted != null) {
          // Use `widget` to access properties of the *current* widget
          widget.onMounted!(widget);
        }
      }))
      ..addJavaScriptChannel(
        'highcharts_flutter_channel',
        onMessageReceived: (e) async {
          final dataIndex = e.message.indexOf('\n');

          final callbackKey =
              (dataIndex < 0 ? e.message : e.message.substring(0, dataIndex));
          final data = (dataIndex < 0
              ? []
              : (jsonDecode(e.message.substring(dataIndex + 1)) ?? []));

          if (callbackKey == 'highcharts_flutter.chart') {
            if (widget.onLoaded != null) {
              widget.onLoaded!(widget);
            }
            return;
          }

          if (callbackKey == 'highcharts_flutter.scroll') {
            if (onScrollDelta != null) {
              final deltaX = data.isNotEmpty && data[0] is num
                  ? (data[0] as num).toDouble()
                  : 0.0;
              final deltaY = data.length > 1 && data[1] is num
                  ? (data[1] as num).toDouble()
                  : 0.0;
              onScrollDelta!(deltaX, deltaY);
            }
            return;
          }

          if (HighchartsCallback.registry.containsKey(callbackKey)) {
            HighchartsCallback.registry[callbackKey]!(data);
            return;
          }

          // Use `widget._events` to access the map on the current widget
          if (widget._events.containsKey(callbackKey)) {
            for (final callback in List.from(widget._events[callbackKey]!)) {
              await callback(data);
            }
            return;
          }

          if (widget.debug) {
            debugPrint('Unhandled callback: ${e.message}');
          }
        },
      );

    final gestureRecognizers =
        widget.gestureRecognizers ?? HighchartsView.defaultGestureRecognizers;

    if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      _webView = WebViewWidget.fromPlatformCreationParams(
        params: AndroidWebViewWidgetCreationParams(
          controller: webViewController.platform,
          displayWithHybridComposition: true, // Fix scrolling interference
          gestureRecognizers: gestureRecognizers,
        ),
      );
    } else {
      _webView = WebViewWidget(
        controller: webViewController,
        gestureRecognizers: gestureRecognizers,
      );
    }
  }

  void transfer(_HighchartsViewStateBridge oldStateBridge) {
    _webView = oldStateBridge._webView;
    _webViewController = oldStateBridge._webViewController;
  }
}
