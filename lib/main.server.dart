/// Server entrypoint: renders `content/` to static HTML at build time.
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_content/theme.dart';

import 'components/sections.dart';
import 'layout/portfolio_layout.dart';
import 'main.server.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);
  runApp(
    ContentApp(
      parsers: [MarkdownParser()],
      // The site has its own stylesheet (web/styles.css).
      theme: const ContentTheme.none(),
      components: contentComponents,
      layouts: const [PortfolioLayout()],
    ),
  );
}
