import 'package:stayverse/core/commonLibs/common_libs.dart';
import 'package:stayverse/shared/skeleton.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaystackCheckoutArgs {
  const PaystackCheckoutArgs({required this.url, required this.reference});
  final String url;
  final String reference;
}

class PayStackPage extends StatefulWidget {
  final String url;
  final String? reference;
  static const route = '/PayStackPage';

  const PayStackPage({
    super.key,
    required this.url,
    this.reference,
  });

  @override
  State<PayStackPage> createState() => _PayStackPage();
}

class _PayStackPage extends State<PayStackPage> {
  late WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            final trusted = uri?.scheme == 'https' &&
                ['stayverse.com', 'www.stayverse.com'].contains(uri?.host);
            final returnedReference = uri?.queryParameters['reference'] ??
                uri?.queryParameters['trxref'];
            if (trusted &&
                (request.url.contains('/cancel') ||
                    (returnedReference != null &&
                        (widget.reference == null ||
                            returnedReference == widget.reference)))) {
              $navigate.backWithParameters(
                  args: request.url.contains('/cancel') ? false : true);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return BrimSkeleton(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          'Wallet',
          style: $styles.text.body.copyWith(
            color: $styles.colors.black,
            fontSize: 20,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextButton(
              onPressed: () => $navigate.backWithParameters(args: true),
              child: const Text('Check payment status'),
            ),
          )),
      body: WebViewWidget(controller: _controller),
      isBusy: false,
    );
  }
}
