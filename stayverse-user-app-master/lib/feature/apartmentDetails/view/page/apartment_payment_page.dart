import '../../service/wallet_booking_flow.dart';
// File: apartment_payment_page.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayverse/core/commonLibs/common_libs.dart';
import 'package:stayverse/core/data/enum/enums.dart';
import 'package:stayverse/core/extension/extension.dart';
import 'package:stayverse/core/service/toast_service.dart';
import 'package:stayverse/core/util/image/app_assets.dart';
import 'package:stayverse/feature/apartmentDetails/controller/booking_payment_controller.dart';
import 'package:stayverse/feature/apartmentDetails/model/data/booking_data.dart';
import 'package:stayverse/feature/apartmentDetails/model/data/booking_request.dart';
import 'package:stayverse/feature/apartmentDetails/view/component/amount_section.dart';
import 'package:stayverse/feature/apartmentDetails/view/component/transfer_details_card.dart';
import 'package:stayverse/feature/dashboard/controller/dashboard_controller.dart';
import 'package:stayverse/feature/wallet/controller/wallet_controller.dart';
import 'package:stayverse/feature/wallet/view/page/paystack_page.dart';
import 'package:stayverse/shared/app_back_button.dart';
import 'package:stayverse/shared/buttons.dart';
import 'package:stayverse/shared/skeleton.dart';

import 'booking_confrimed.dart';

class ApartmentPaymentPage extends ConsumerStatefulWidget {
  static const route = '/ApartmentPaymentPage';
  final BookingData? bookingData;

  const ApartmentPaymentPage({super.key, this.bookingData});

  @override
  ConsumerState<ApartmentPaymentPage> createState() =>
      _ApartmentPaymentPageState();
}

class _ApartmentPaymentPageState extends ConsumerState<ApartmentPaymentPage> {
  bool _submitting = false;
  @override
  Widget build(BuildContext context) {
    final bookingData = widget.bookingData;

    return BrimSkeleton(
      isBusy: _submitting,
      backgroundColor: Colors.white,
      bodyPadding: EdgeInsets.zero,
      appBar: AppBar(
        backgroundColor: context.color.primary.withValues(alpha: 0.1),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: const AppBackButton(),
        title: const Text(
          'Confirm Payment',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 0.2.sh,
            decoration: BoxDecoration(
                color: context.color.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(0.2.sh),
                  bottomRight: Radius.circular(0.2.sh),
                )),
            child: Center(child: Image.asset(AppAsset.bigSmile)),
          ),
          const Gap(15),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AmountDetailsSection(amount: bookingData?.totalPrice),
                    const Gap(15),
                    TransferSection(
                      apartmentFee: bookingData?.apartmentPrice,
                      cautionFee: bookingData?.cautionFee,
                    ),
                    const Gap(25),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        border: Border.all(color: const Color(0xFFF4F4F4)),
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      child: Text(
                        'Note: Caution Fees would be refunded to your wallet 24hrs after checking out.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    const Gap(25),
                    AppBtn.from(
                      text: "Book Apartment",
                      expand: true,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      onPressed:
                          _submitting ? null : () => _submit(bookingData),
                    ),
                    const Gap(20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BookingData? data) async {
    if (_submitting || data == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final flow = WalletBookingFlow(
        balance: () async {
          final refreshed =
              await ref.read(dashboadController.notifier).refreshUser();
          if (!refreshed) return null;
          return mounted ? ref.read(dashboadController).user?.balance : null;
        },
        initialize: (amount) async {
          final response =
              await ref.read(walletController.notifier).fundWallet(amount);
          final url = response?.data?.authorizationUrl;
          final reference = response?.data?.reference;
          if (url == null ||
              url.isEmpty ||
              reference == null ||
              reference.isEmpty) {
            return null;
          }
          return CheckoutSession(url: url, reference: reference);
        },
        checkout: (session) async {
          if (!mounted) return false;
          return await $navigate.toWithParameters(PayStackPage.route,
                  args: PaystackCheckoutArgs(
                      url: session.url, reference: session.reference)) ==
              true;
        },
        verify: (reference) =>
            ref.read(walletController.notifier).verifyPayment(reference),
        book: () async {
          if (!mounted) return false;
          return ref.read(bookingPaymenrController.notifier).bookService(
              BookingRequest(
                  serviceType: ServiceType.apartment,
                  apartmentId: data.apartment?.id ?? '',
                  startDate: data.dateRange.start,
                  endDate: data.dateRange.end,
                  totalAmout: data.totalPrice));
        },
      );
      final success = await flow.run(data.totalPrice);
      if (success && mounted) {
        await ref.read(walletController.notifier).getTransactionHistory();
        $navigate.replaceWithParameters(ApartmentBookingConfrim.route,
            args: data);
      }
    } on StateError catch (error) {
      BrimToast.showError(error.message.toString());
    } catch (_) {
      BrimToast.showError(
          'Unable to complete this booking. Please check your wallet and try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
