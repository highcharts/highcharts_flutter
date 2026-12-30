## Unreleased

* Fixed tooltip not following the finger on Android, when the chart is placed
  inside a scrollable or another gesture-detecting widget. (#75)
* Added `gestureRecognizers` option to control which gestures the chart claims
  from parent widgets.

## 1.3.0

* Added `scrollParentOnWheel` option to forward mouse-wheel/trackpad scrolling
  from the chart WebView to the parent `Scrollable`. (#76)
* Added a demo for hex color stops on the color axis.
* Added a heatmap demo and bundled the `heatmap` module. (#77)
* Fixed hex codes being interpreted as private fields. (#73)
* Fixed missing `event` reference in JavaScript-based callbacks. (#82)
* Updated bundled Highcharts to v13.1.1.
* Updated license statements with EULA and SLA v19.0.
* Updated the example project to iOS deployment target 15.0 for current
  Xcode.

## 1.2.0

* Fixed wrong scroll position after hard reload when using ScrollablePlotArea (#69)
* Added a new demo for performance testing.

## 1.2.0-rc.1

* Added exporting functions to Highcharts widgets. (#11)
* Added support for JSON options in Highcharts widgets. (#64)
* Improved asset loading from unstable sources.
* Improved internal handling of base classes.
* Replaced Highcharts CDN with bundled JavaScript as default.

## 1.1.2

* Fixed chart disappearance on rebuild. (#65)

## 1.1.1

* Fixed blue box appearing after tap. (#63)
* Improved generated documentation.

## 1.1.0

* Fixed changelog.

## 1.1.0-rc.1

* Added boost as a default loaded module.
* Added css option to product widgets. (#7)
* Added example for Highcharts Stock with Navigator.
* Added keepAlive option as default to product widgets. (#56)
* Removed link from credits until open in browser is implemented.
* Removed state from product widgets. (#59)
* Fixed reference errors with multiple charts in scroll lists. (#59)
* Fixed unintended selects after long-tab in iOS. (#42)

## 1.0.0

* Improved line-refresh-chart example.
* Fixed type mapping for JavaScript-based formatter callbacks.

## 1.0.0-rc.1

* Added HighchartsCallback.
* Added callback to flutter_refresh_chart example.
* Added support for onError, onLoading, onLoaded. (#52)
* Added support for Flutter callbacks in options. (#23)
* Added support for JavaScript callbacks in options. (#23)

## 0.4.0

* Added new demos for Accessibility and OHLC. (#43)
* Added new demos for Highcharts Stock, Maps, Gantt.
* Added support for data point objects.
* Improved compatibility of hello_world demo.
* Fixed generic series options.
* Fixed series data with single value.

## 0.3.0

* Added API documentation to all options.
* Added flexible chart; set width and height to 0.
* Improved CSP for JavaScript.
* Improved accessibility of webview.
* Improved complex_demo.


## 0.2.0

* Added support for local JavaScript assets.
* Added pictorial_chart example.
* Improved chart refresh on web target.
* Updated line_refresh_chart example with local JavaScript asset.


## 0.1.1

* Improved formatting of dart code.
* Improved license details.
* Improved package description.


## 0.1.0

* Added support for custom JavaScript injection
* Added new examples and improved existing examples
* Fixed expanding and sizing of Highcharts widget (#36)
* Fixed JSON of categories data in series (#34)


## 0.0.5

* Added basic refresh support for web target (#24)
* Added experimental union types (#20)
* Improved annotations (#9)
* Improved examples (#19, #20)
* Fixed Highcharts Stock constructor (#27)
* Fixed options JSON (#26) 


## 0.0.4

* Added web integration (refresh not supported)
* Updated hamburger menu to be hidden by default
* Updated the amount of loaded modules to the following basics:
  - highcharts
  - highcharts-more
  - modules/accessibility
  - modules/annotations
  - modules/broken-axis
  - modules/data
  - modules/exporting (not working yet)
  - modules/offline-exporting (not working yet)
  - modules/maps
  - modules/stocks
* Upgraded dependencies and integrations
* Fixed missing option to add / remove hamburger menu


## 0.0.3

* Added implicit options exports.
* Improved examples.
* Improved options types.
* Improved refresh.
* Fixed file names.
* Fixed menu issue.
* Fixed series update.


## 0.0.2

* Improved hello-world example.
* Fixed debugging issue in Safari.
* Fixed factory issue.
* Fixed options types.
* Fixed refresh issue.
* Fixed transparence issue.
* Removed some internal types.


## 0.0.1

* Initial preview.
