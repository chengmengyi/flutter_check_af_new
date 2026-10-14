import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef RequestSuccessListener = void Function();
typedef RequestErrorListener = void Function(
    int errorCode, String errorMessage);

enum AFMediationNetwork {
  ironSource,
  applovinMax,
  googleAdMob,
  fyber,
  appodeal,
  admost,
  topon,
  tradplus,
  yandex,
  chartboost,
  unity,
  toponPte,
  customMediation,
  directMonetizationNetwork;

  String get value => switch (this) {
        AFMediationNetwork.ironSource => 'ironsource',
        AFMediationNetwork.applovinMax => 'applovin_max',
        AFMediationNetwork.googleAdMob => 'google_admob',
        AFMediationNetwork.fyber => 'fyber',
        AFMediationNetwork.appodeal => 'appodeal',
        AFMediationNetwork.admost => 'admost',
        AFMediationNetwork.topon => 'topon',
        AFMediationNetwork.tradplus => 'tradplus',
        AFMediationNetwork.yandex => 'yandex',
        AFMediationNetwork.chartboost => 'chartboost',
        AFMediationNetwork.unity => 'unity',
        AFMediationNetwork.toponPte => 'topon_pte',
        AFMediationNetwork.customMediation => 'custom_mediation',
        AFMediationNetwork.directMonetizationNetwork =>
          'direct_monetization_network',
      };
}

class AppsFlyerOptions {
  const AppsFlyerOptions({
    required this.afDevKey,
    required this.appId,
    this.timeToWaitForATTUserAuthorization,
    this.disableAdvertisingIdentifier = false,
    this.disableCollectASA = false,
    this.manualStart = false,
    this.showDebug = false,
  });

  final String afDevKey;
  final String appId;
  final int? timeToWaitForATTUserAuthorization;
  final bool disableAdvertisingIdentifier;
  final bool disableCollectASA;
  final bool manualStart;
  final bool showDebug;

  Map<String, dynamic> toMap({required bool registerConversionDataCallback}) {
    return <String, dynamic>{
      'afDevKey': afDevKey,
      'afAppId': appId,
      'timeToWaitForATTUserAuthorization': timeToWaitForATTUserAuthorization,
      'disableAdvertisingIdentifier': disableAdvertisingIdentifier,
      'disableCollectASA': disableCollectASA,
      'manualStart': manualStart,
      'isDebug': showDebug,
      'GCD': registerConversionDataCallback,
      'UDL': false,
      'appInviteOneLink': null,
    };
  }
}

class AdRevenueData {
  const AdRevenueData({
    required this.monetizationNetwork,
    required this.mediationNetwork,
    required this.currencyIso4217Code,
    required this.revenue,
    this.additionalParameters,
  });

  final String monetizationNetwork;
  final String mediationNetwork;
  final String currencyIso4217Code;
  final double revenue;
  final Map<String, dynamic>? additionalParameters;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'monetizationNetwork': monetizationNetwork,
        'mediationNetwork': mediationNetwork,
        'currencyIso4217Code': currencyIso4217Code,
        'revenue': revenue,
        'additionalParameters': additionalParameters,
      };
}

class AppsflyerSdk {
  AppsflyerSdk(this.options);

  static const MethodChannel _methodChannel = MethodChannel('af-api');
  static const MethodChannel _callbackChannel = MethodChannel('callbacks');
  static final Map<String, void Function(dynamic)> _callbacks =
      <String, void Function(dynamic)>{};
  static bool _callbackHandlerInstalled = false;

  final AppsFlyerOptions options;
  bool _isSdkStarted = false;

  Future<dynamic> initSdk({bool registerConversionDataCallback = false}) {
    debugPrint('check user---> af channel initSdk invoke');
    return _methodChannel
        .invokeMethod<dynamic>(
      'initSdk',
      options.toMap(
        registerConversionDataCallback: registerConversionDataCallback,
      ),
    )
        .then((dynamic result) {
      debugPrint('check user---> af channel initSdk result--->$result');
      return result;
    }).catchError((Object error, StackTrace stackTrace) {
      debugPrint('check user---> af channel initSdk error--->$error');
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> setCustomerUserId(String id) async {
    debugPrint('check user---> af channel setCustomerUserId invoke');
    try {
      await _methodChannel.invokeMethod<void>(
        'setCustomerUserId',
        <String, dynamic>{'id': id},
      );
      debugPrint('check user---> af channel setCustomerUserId success');
    } catch (error) {
      debugPrint('check user---> af channel setCustomerUserId error--->$error');
      rethrow;
    }
  }

  Future<void> onInstallConversionData(void Function(dynamic) callback) async {
    debugPrint('check user---> af channel register conversion listener');
    _installCallbackHandler();
    _callbacks['onInstallConversionData'] = callback;
    await _callbackChannel.invokeMethod<void>(
      'startListening',
      'onInstallConversionData',
    );
    debugPrint('check user---> af channel conversion listener ready');
  }

  void startSDK({
    RequestSuccessListener? onSuccess,
    RequestErrorListener? onError,
  }) {
    if (_isSdkStarted) {
      return;
    }
    _isSdkStarted = true;
    _methodChannel.setMethodCallHandler((MethodCall call) async {
      switch (call.method) {
        case 'onNativeStartEntered':
          debugPrint(
              'check user---> af native start entered--->${call.arguments}');
          return;
        case 'onNativeStartReturned':
          debugPrint(
              'check user---> af native start returned--->${call.arguments}');
          return;
        case 'onNativeHeadlessSessionLogged':
          debugPrint(
              'check user---> af native headless logSession called--->${call.arguments}');
          return;
        case 'onSuccess':
          debugPrint('check user---> af native request success callback');
          onSuccess?.call();
          _methodChannel.setMethodCallHandler(null);
          return;
        case 'onError':
          debugPrint(
              'check user---> af native request error callback--->${call.arguments}');
          _isSdkStarted = false;
          final Map<dynamic, dynamic> arguments =
              call.arguments as Map<dynamic, dynamic>;
          onError?.call(
            arguments['errorCode'] as int,
            arguments['errorMessage'] as String,
          );
          _methodChannel.setMethodCallHandler(null);
          return;
      }
    });
    debugPrint('check user---> af channel startSDKwithHandler invoke');
    _methodChannel.invokeMethod<void>('startSDKwithHandler').then((_) {
      debugPrint('check user---> af channel startSDKwithHandler accepted');
    }).catchError((Object error, StackTrace stackTrace) {
      _isSdkStarted = false;
      debugPrint(
          'check user---> af channel startSDKwithHandler error--->$error');
    });
  }

  Future<bool?> logEvent(String eventName, Map? eventValues) {
    return _methodChannel.invokeMethod<bool>('logEvent', <String, dynamic>{
      'eventName': eventName,
      'eventValues': eventValues,
    });
  }

  Future<void> logAdRevenue(AdRevenueData adRevenueData) {
    return _methodChannel.invokeMethod<void>(
      'logAdRevenue',
      adRevenueData.toMap(),
    );
  }

  static void _installCallbackHandler() {
    if (_callbackHandlerInstalled) {
      return;
    }
    _callbackHandlerInstalled = true;
    _callbackChannel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'callListener') {
        return;
      }
      final Map<String, dynamic> message =
          jsonDecode(call.arguments as String) as Map<String, dynamic>;
      debugPrint('check user---> af callback channel message--->$message');
      final String id = message['id'] as String;
      final void Function(dynamic)? callback = _callbacks[id];
      if (callback == null) {
        return;
      }
      if (id == 'onInstallConversionData') {
        callback(<String, dynamic>{
          'status': message['status'],
          'payload': jsonDecode(message['data'] as String),
        });
      } else {
        callback(message['data']);
      }
    });
  }
}
