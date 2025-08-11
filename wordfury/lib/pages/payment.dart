import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';
import '../global.dart';
import '../i118n.dart';
import '../service.dart';
import 'package:go_router/go_router.dart';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

var globalData = GlobalData();

final bool _kAutoConsume = (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) || true;

const String _kConsumableId = 'com.vgoapp.bole.point1';
const String _kConsumableId2 = 'com.vgoapp.bole.point2';
const String _kConsumableId3 = 'com.vgoapp.bole.point3';
const String _kConsumableId4 = 'com.vgoapp.bole.point4';
const List<String> _kProductIds = <String>[
  _kConsumableId,
  _kConsumableId4,
  _kConsumableId2,
  _kConsumableId3
];

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<String> _notFoundIds = <String>[];
  List<ProductDetails> _products = <ProductDetails>[];
  List<PurchaseDetails> _purchases = <PurchaseDetails>[];
  List<String> _consumables = <String>[];
  bool _isAvailable = false;
  bool _purchasePending = false;
  bool _loading = true;
  final bool _isAlipay = false;
  String? _queryProductError;

  Future<void> initStoreInfo() async {
    final bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      setState(() {
        _isAvailable = isAvailable;
        _products = <ProductDetails>[];
        _purchases = <PurchaseDetails>[];
        _notFoundIds = <String>[];
        _consumables = <String>[];
        _purchasePending = false;
        _loading = false;
      });

      return;
    }

    if ((Platform.isIOS || Platform.isMacOS) && !_isAlipay) {
      final InAppPurchaseStoreKitPlatformAddition iosPlatformAddition =
      _inAppPurchase
          .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    }

    final ProductDetailsResponse productDetailResponse =
    await _inAppPurchase.queryProductDetails(_kProductIds.toSet());
    if (productDetailResponse.error != null) {
      setState(() {
        _queryProductError = productDetailResponse.error!.message;
        _isAvailable = isAvailable;
        _products = productDetailResponse.productDetails;
        _purchases = <PurchaseDetails>[];
        _notFoundIds = productDetailResponse.notFoundIDs;
        _consumables = <String>[];
        _purchasePending = false;
        _loading = false;
      });
      return;
    }

    if (productDetailResponse.productDetails.isEmpty) {
      setState(() {
        _queryProductError = null;
        _isAvailable = isAvailable;
        _products = productDetailResponse.productDetails;
        _purchases = <PurchaseDetails>[];
        _notFoundIds = productDetailResponse.notFoundIDs;
        _consumables = <String>[];
        _purchasePending = false;
        _loading = false;
      });
      return;
    }

    setState(() {
      _isAvailable = isAvailable;
      _products = productDetailResponse.productDetails;
      _notFoundIds = productDetailResponse.notFoundIDs;
      _purchasePending = false;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      if ((Platform.isIOS || Platform.isMacOS) && !_isAlipay) {
        final Stream<List<PurchaseDetails>> purchaseUpdated =
            _inAppPurchase.purchaseStream;
        _subscription =
            purchaseUpdated.listen((List<PurchaseDetails> purchaseDetailsList) {
              _listenToPurchaseUpdated(purchaseDetailsList);
            }, onDone: () {
              _subscription.cancel();
            }, onError: (Object error) {
              // handle error here.
            });
        initStoreInfo();
      }
    }
  }
  Widget _buildProductList() {
    if(!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
      if (_loading) {
        return Container(
            child: ListTile(
              leading: const CircularProgressIndicator(),
              title: Text("加载产品中...".i18n),
            ));
      }
      if (!_isAvailable) {
        return  Container();
      }
      ListTile productHeader = ListTile(title: Text("充值字数额度".i18n));
      final List<ListTile> productList = <ListTile>[];
      if (_notFoundIds.isNotEmpty) {
        productList.add(ListTile(
            title: Text('[${_notFoundIds.join(", ")}] not found',
                style: TextStyle(color: ThemeData
                    .light()
                    .colorScheme
                    .error)),
            subtitle: const Text(
                'This app needs special configuration to run. Please see example/README.md for instructions.')));
      }

      final Map<String, PurchaseDetails> purchases =
      Map<String, PurchaseDetails>.fromEntries(
          _purchases.map((PurchaseDetails purchase) {
            if (purchase.pendingCompletePurchase) {
              _inAppPurchase.completePurchase(purchase);
            }
            return MapEntry<String, PurchaseDetails>(
                purchase.productID, purchase);
          }));
      productList.addAll(_products.map(
            (ProductDetails productDetails) {
          final PurchaseDetails? previousPurchase = purchases[productDetails
              .id];
          return ListTile(
            title: Text(
              productDetails.title,
            ),
            subtitle: Text(
              productDetails.description,
            ),
            trailing: previousPurchase != null
                ? IconButton(
                onPressed: () => confirmPriceChange(context),
                icon: const Icon(Icons.upgrade))
                : TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white, backgroundColor: Theme
                  .of(context)
                  .primaryColor,
              ),
              onPressed: () {
                late PurchaseParam purchaseParam;

                purchaseParam = PurchaseParam(
                  productDetails: productDetails,
                );

                if (productDetails.id == _kConsumableId) {
                  _inAppPurchase.buyConsumable(
                      purchaseParam: purchaseParam,
                      autoConsume: _kAutoConsume);
                } else {
                  _inAppPurchase.buyNonConsumable(
                      purchaseParam: purchaseParam);
                }
                _inAppPurchase.buyConsumable(
                    purchaseParam: purchaseParam,
                    autoConsume: _kAutoConsume);
              },
              child: Text(productDetails.price),
            ),
          );
        },
      ));

      return Container(child: Column(children: productList));
    }else{
      return Container();
    }
  }

  void showPendingUI() {
    setState(() {
      _purchasePending = true;
    });
  }

  Future<void> deliverProduct(PurchaseDetails purchaseDetails) async {
    int tokens=0;
    // IMPORTANT!! Always verify purchase details before delivering the product.
    tokens = await makeOrder(
        purchaseDetails.purchaseID,
        purchaseDetails.productID,
        purchaseDetails.status.toString(),
        purchaseDetails.transactionDate,
        purchaseDetails.verificationData.localVerificationData);
    if (tokens > 0) {
      globalData.settingBox.put('tokens',globalData.settingBox.get('tokens') + tokens);
      globalData.settingBox.put('tokensOfUse',globalData.settingBox.get('tokensOfUse'));

      setState(() {
        _purchasePending = false;
        // _consumables = consumables;
        context.pop();

      });
    } else {
      setState(() {
        _purchasePending = false;
        context.pop();

        // _consumables = consumables;
      });
    }
  }

  void handleError(IAPError error) {
    setState(() {
      _purchasePending = false;
    });
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) {
    // IMPORTANT!! Always verify a purchase before delivering the product.
    // For the purpose of an example, we directly return true.
    return Future<bool>.value(true);
  }

  void _handleInvalidPurchase(PurchaseDetails purchaseDetails) {
    // handle invalid purchase here if  _verifyPurchase` failed.
    setState(() {
      _purchasePending = false;
    });
  }

  Future<void> _listenToPurchaseUpdated(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        showPendingUI();
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          final bool valid = await _verifyPurchase(purchaseDetails);
          if (valid) {
            deliverProduct(purchaseDetails);
          } else {
            _handleInvalidPurchase(purchaseDetails);
            return;
          }
        }

        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  Future<void> confirmPriceChange(BuildContext context) async {
    if (Platform.isIOS || Platform.isMacOS) {
      final InAppPurchaseStoreKitPlatformAddition iapStoreKitPlatformAddition =
      _inAppPurchase
          .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
      await iapStoreKitPlatformAddition.showPriceConsentIfNeeded();
    }
  }

  Widget _buildCheckListItem(String title, String subtitle) {
    return ListTile(
      leading: const Icon(Icons.check_circle, color: Colors.blue),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
  Widget _buildActionButton(BuildContext context,String button,String url) {
    if (kIsWeb || Platform.isAndroid || Platform.isWindows || _isAlipay) {
      return Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          child: ElevatedButton(
            onPressed: () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(
                    uri, mode: LaunchMode.externalNonBrowserApplication);
              } else {
                throw 'Could not launch $url';
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme
                  .of(context)
                  .primaryColorLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // 设定圆角半径
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(10),
              child: Text(button.i18n),
            ),
          ));
    }else{
      return Container();
    }
  }
  Widget _buildIntro(BuildContext context) {
    String aliurl = 'https://wallebot.co/users/alipay/${globalData.settingBox.get('userId')}';
    String stripeurl = 'https://wallebot.co/stripe/payurl/${globalData.settingBox.get('userId')}';

    return Container(
      padding: const EdgeInsets.all(16),
      child: ListView(
    children: <Widget>[
    Container(
    padding: const EdgeInsets.all(8),
    color: Colors.red,
    child: const Text('Walle Plus',
    style: TextStyle(
    color: Colors.white,
      fontWeight: FontWeight.bold
    ),
    ),
    ),
    const SizedBox(height: 16),
    Text('10X 生产力'.i18n,
    style: const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    ),
    ),
    const SizedBox(height: 16),
      _buildCheckListItem('GPT-4 访问权限'.i18n, 'GPT4 Turbo, GPT4 Vision'),
      _buildCheckListItem('DallE-3 访问权限'.i18n, '发挥你的创意，AI绘画'.i18n),
      _buildCheckListItem('ChatPDF和网页访问'.i18n, '摘要和阅读你的PDF和网页'.i18n),
      _buildCheckListItem('按需计费'.i18n, '我们根据你的Token使用数量来计费'.i18n),

      const SizedBox(height: 16),

      _buildActionButton(context,'信用卡充值'.i18n,stripeurl),
      _buildActionButton(context,'支付宝充值'.i18n,aliurl),
      _buildProductList(),

    ],
    ),
    );
  }
    @override
  Widget build(BuildContext context) {
    Widget stack;
      if (_queryProductError == null) {
        stack = Stack(children: [
          // _buildConnectionCheckTile(),
          _buildIntro(context),

          // _buildConsumableBox(),
          // _buildRestoreButton(),
        ]);
      } else {
        stack = Center(
          child: Text(_queryProductError!),
        );
      }
      if (_purchasePending) {
        stack = const Stack(
          children: <Widget>[
            Center(
              child: CircularProgressIndicator(),
            ),
          ],
        );
    }
    return Scaffold(
        appBar: AppBar(
    title:Text("立即充值".i18n)),
    body:SafeArea(child: Container(child: stack,),),
    );
  }

}