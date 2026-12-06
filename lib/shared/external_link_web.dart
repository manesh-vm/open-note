import 'package:web/web.dart' as web;

/// Opens [url] in a new tab without giving the page access to this one.
void openExternalLink(String url) {
  web.window.open(url, '_blank', 'noopener,noreferrer');
}
