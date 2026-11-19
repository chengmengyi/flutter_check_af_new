import 'dart:io';
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:flutter_check_af_new/callback/request_callback.dart';
import 'package:flutter_check_af_new/flutter_check_af_new.dart';
import 'package:flutter_check_af_new/storage/storage_hep.dart';

class RequestReferrer {
  int _requestNum = 0;
  final RequestCallback requestCallback;

  RequestReferrer({required this.requestCallback});

  Future<void> init() async {
    if (Platform.isIOS || _requestNum >= 15) return;
    final cached = AfStorageHep.instance.getLocalReferrerStr();
    if (cached.isNotEmpty) {
      requestCallback.requestReferrerCallback.startRequestReferrer.call();
      requestCallback.requestReferrerCallback.requestSuccess.call(cached);
      return;
    }
    try {
      if (_requestNum == 0) {
        requestCallback.requestReferrerCallback.startRequestReferrer.call();
      }
      final details = await PlayInstallReferrer.installReferrer;
      final referrer = details.installReferrer ?? '';
      FlutterCheckAf.instance
          .log('check user---> request referrer result--->$referrer');
      if (referrer.isNotEmpty) {
        requestCallback.requestReferrerCallback.requestSuccess.call(referrer);
        AfStorageHep.instance.saveLocalReferrerStr(referrer);
      } else {
        _requestNum++;
        await init();
      }
    } catch (_) {
      _requestNum++;
      await init();
    }
  }
}
