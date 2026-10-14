import 'package:flutter_check_af_new/appsflyer_sdk_internal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_check_af_new/flutter_check_af_new.dart';
import 'package:flutter_check_af_new/callback/request_callback.dart';
import 'package:flutter_check_af_new/storage/storage_hep.dart';

class RequestAf{
  String afKey;
  String afAppId;
  String distinctId;
  RequestCallback requestCallback;

  AppsflyerSdk? _appsflyerSdk;
  Function()? aPackageAfCall;

  bool afIsB=false;

  RequestAf({
    required this.afKey,
    required this.afAppId,
    required this.distinctId,
    required this.requestCallback,
  });

  init()async{
    _appsflyerSdk=AppsflyerSdk(AppsFlyerOptions(
      afDevKey: afKey,
      appId: afAppId,
      timeToWaitForATTUserAuthorization: 8,
      disableAdvertisingIdentifier: false,
      disableCollectASA: false,
      manualStart: true,
      showDebug: kDebugMode,
    ));
    await _appsflyerSdk?.initSdk(registerConversionDataCallback: true);
    _appsflyerSdk?.setCustomerUserId(distinctId);
    _appsflyerSdk?.onInstallConversionData((res){
      FlutterCheckAf.instance.log("check user---> request af result-->$res");
      try{
        if(res["status"]=="success"){
          var status = res["payload"]["af_status"].toString();
          var isB = !status.contains("Organic");
          afIsB=isB;
          requestCallback.requestAfCallback.requestSuccess.call(afIsB,status);
          if(isB){
            if(AfStorageHep.instance.getAfResult().isEmpty){
              requestCallback.requestAfCallback.firstRequestAfB.call();
              AfStorageHep.instance.saveAfResult(status);
            }
            aPackageAfCall?.call();
          }
        }
      }catch(e){
        FlutterCheckAf.instance.log("check user---> parse request af result failed--->$e");
      }
    });

    requestCallback.requestAfCallback.startRequestAf.call();
    _startAf();
  }

  _startAf(){
    FlutterCheckAf.instance.log("check user---> start request af");
    _appsflyerSdk?.startSDK(
        onSuccess: (){
          FlutterCheckAf.instance.log("check user---> initAppsflyer success");
          requestCallback.requestAfCallback.startAfSuccess.call();
        },
        onError: (code,msg){
          FlutterCheckAf.instance.log("check user---> initAppsflyer fail--->$code---->$msg");
          requestCallback.requestAfCallback.startAfFail.call(code,msg);
          Future.delayed(const Duration(milliseconds: 1000),(){
            _startAf();
          });
        }
    );
  }

  setAPackageAfCall(Function() call){
    aPackageAfCall=call;
  }

  uploadAdRevenue(String networkName,double revenue,String adId,String pointName,AFMediationNetwork mediationNetwork,String currencyCode){
    FlutterCheckAf.instance.log("check user---> logAdRevenue--->networkName:$networkName--revenue:$revenue--adId:$adId--pointName:$pointName--currencyCode:$currencyCode");
    _appsflyerSdk?.logAdRevenue(
        AdRevenueData(
            monetizationNetwork: networkName,
            mediationNetwork: mediationNetwork.value,
            currencyIso4217Code: currencyCode,
            revenue: revenue,
            additionalParameters: {
              "adRevenueUnit": adId,
              "adRevenuePlacement": pointName,
            }
        )
    );
  }

  logEvent({
    required String eventName,
    Map? eventValues,
})async{
    FlutterCheckAf.instance.log("check user---> logEvent--->params--->networkName:$eventName-->eventValues:$eventValues");
    var result = await _appsflyerSdk?.logEvent(eventName, eventValues);
    FlutterCheckAf.instance.log("check user---> logEvent--->result:$result---->networkName:$eventName-->eventValues:$eventValues");
  }
}

