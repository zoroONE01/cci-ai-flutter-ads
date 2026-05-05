import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Bank Logo (64 banks × 3 styles)
/// Figma: bank logo.json (square/frame/horizontal variants)
class BankLogo extends StatelessWidget {
  final BankName bank;
  final BankLogoStyle style;
  final double? size;
  final VoidCallback? onTap;

  const BankLogo({
    super.key,
    required this.bank,
    this.style = BankLogoStyle.square,
    this.size,
    this.onTap,
  });

  double get _defaultSize {
    switch (style) {
      case BankLogoStyle.square: return 40;
      case BankLogoStyle.inAFrame: return 80;
      case BankLogoStyle.horizontalFit: return 40;
    }
  }

  double get _cornerRadius {
    switch (style) {
      case BankLogoStyle.square: return AppSpacing.radiusXs;
      case BankLogoStyle.inAFrame: return AppSpacing.radiusSm;
      case BankLogoStyle.horizontalFit: return AppSpacing.radiusXs;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size ?? _defaultSize,
        height: size ?? _defaultSize,
        decoration: BoxDecoration(
          color: _bankColor,
          borderRadius: BorderRadius.circular(_cornerRadius),
        ),
        child: Center(
          child: Text(
            _bankInitials,
            style: TextStyle(
              color: AppColors.white,
              fontSize: size != null ? size! * 0.4 : _defaultSize * 0.4,
              fontWeight: AppTypography.bold,
            ),
          ),
        ),
      ),
    );
  }

  Color get _bankColor {
    switch (bank) {
      case BankName.smfg:
      case BankName.abbank: return const Color(0xFF0066CC);
      case BankName.wooriBank: return const Color(0xFF0869AB);
      case BankName.vpBank: return const Color(0xFFE00500);
      case BankName.vietinBank: return const Color(0xFFDEDEDE);
      case BankName.vietcombank: return const Color(0xFF0033A0);
      case BankName.vietCapitalBank: return const Color(0xFF0066CC);
      case BankName.vietABank: return const Color(0xFFFF6600);
      case BankName.vib: return const Color(0xFF0066B3);
      case BankName.ubsp: return const Color(0xFF009245);
      case BankName.tymeBank:
      case BankName.tyme: return const Color(0xFFFF6F00);
      case BankName.tpBank: return const Color(0xFF0066CC);
      case BankName.timo: return const Color(0xFFE60000);
      case BankName.techcombank: return const Color(0xFF004499);
      case BankName.standardChartered: return const Color(0xFF00857C);
      case BankName.shinhanBank: return const Color(0xFF005D36);
      case BankName.shb: return const Color(0xFF00539B);
      case BankName.seaBank: return const Color(0xFF00A651);
      case BankName.scotiabank: return const Color(0xFFE60000);
      case BankName.scb: return const Color(0xFFDEDEDE);
      case BankName.pvcomBank: return const Color(0xFF0066CC);
      case BankName.publicBank: return const Color(0xFF0033A0);
      case BankName.pgBank: return const Color(0xFF009247);
      case BankName.oceanBank: return const Color(0xFF004F92);
      case BankName.ocb: return const Color(0xFFFF6600);
      case BankName.ncb: return const Color(0xFF0066CC);
      case BankName.napas: return const Color(0xFFFF6600);
      case BankName.namABank: return const Color(0xFFFFCC00);
      case BankName.msb: return const Color(0xFF00539B);
      case BankName.mizuho: return const Color(0xFF004F92);
      case BankName.megaInternationalCommercialBank: return const Color(0xFFFFCC00);
      case BankName.mbBank: return const Color(0xFF00539B);
      case BankName.maybank: return const Color(0xFFE60000);
      case BankName.lienvietPostBank: return const Color(0xFF0066B3);
      case BankName.kienLongBank: return const Color(0xFFE60000);
      case BankName.kebHanaBank: return const Color(0xFF0066B3);
      case BankName.kb: return const Color(0xFFFFCC00);
      case BankName.ivb: return const Color(0xFF0066B3);
      case BankName.industrialBankOfKorea: return const Color(0xFF0066CC);
      case BankName.hsbc: return const Color(0xFFCC0000);
      case BankName.hongLeongBank: return const Color(0xFFE60000);
      case BankName.hdBank: return const Color(0xFF00539B);
      case BankName.gpBank: return const Color(0xFFE60000);
      case BankName.eximbank: return const Color(0xFF009247);
      case BankName.dsb: return const Color(0xFF004F92);
      case BankName.dongABank: return const Color(0xFF004499);
      case BankName.deutscheBank: return const Color(0xFFFF6600);
      case BankName.commonwealthBank: return const Color(0xFFFF6600);
      case BankName.citibank: return const Color(0xFFCC0000);
      case BankName.cimb: return const Color(0xFF0066B3);
      case BankName.chaseBank: return const Color(0xFFFF6600);
      case BankName.cb: return const Color(0xFFFFCC00);
      case BankName.cathayBank: return const Color(0xFFFF6600);
      case BankName.cakeByVpbank: return const Color(0xFFE00500);
      case BankName.bidv: return const Color(0xFFDEDEDE);
      case BankName.bidc: return const Color(0xFF0066CC);
      case BankName.baovietBank: return const Color(0xFFE60000);
      case BankName.bankOfChina: return const Color(0xFFCC0000);
      case BankName.bangkokBank: return const Color(0xFF004F92);
      case BankName.bacABank: return const Color(0xFF0066CC);
      case BankName.argibank: return const Color(0xFF0066CC);
      case BankName.anz: return const Color(0xFF00539B);
      case BankName.acb: return const Color(0xFFFFCC00);
    }
  }

  String get _bankInitials {
    switch (bank) {
      case BankName.abbank: return 'ABB';
      case BankName.smfg: return 'SMFG';
      case BankName.wooriBank: return 'WB';
      case BankName.vpBank: return 'VPB';
      case BankName.vietinBank: return 'VTB';
      case BankName.vietcombank: return 'VCB';
      case BankName.vietCapitalBank: return 'VCB';
      case BankName.vietABank: return 'VAB';
      case BankName.vib: return 'VIB';
      case BankName.ubsp: return 'UBSP';
      case BankName.tymeBank: return 'TB';
      case BankName.tyme: return 'TYME';
      case BankName.tpBank: return 'TPB';
      case BankName.timo: return 'TIMO';
      case BankName.techcombank: return 'TCB';
      case BankName.standardChartered: return 'SC';
      case BankName.shinhanBank: return 'SHB';
      case BankName.shb: return 'SHB';
      case BankName.seaBank: return 'SEA';
      case BankName.scotiabank: return 'SCOTIA';
      case BankName.scb: return 'SCB';
      case BankName.pvcomBank: return 'PVB';
      case BankName.publicBank: return 'PB';
      case BankName.pgBank: return 'PGB';
      case BankName.oceanBank: return 'OCB';
      case BankName.ocb: return 'OCB';
      case BankName.ncb: return 'NCB';
      case BankName.napas: return 'NAPAS';
      case BankName.namABank: return 'NAB';
      case BankName.msb: return 'MSB';
      case BankName.mizuho: return 'MIZUHO';
      case BankName.megaInternationalCommercialBank: return 'MEGA';
      case BankName.mbBank: return 'MB';
      case BankName.maybank: return 'MAYB';
      case BankName.lienvietPostBank: return 'LPB';
      case BankName.kienLongBank: return 'KLB';
      case BankName.kebHanaBank: return 'KEB';
      case BankName.kb: return 'KB';
      case BankName.ivb: return 'IVB';
      case BankName.industrialBankOfKorea: return 'IBK';
      case BankName.hsbc: return 'HSBC';
      case BankName.hongLeongBank: return 'HLB';
      case BankName.hdBank: return 'HDB';
      case BankName.gpBank: return 'GPB';
      case BankName.eximbank: return 'EXIM';
      case BankName.dsb: return 'DSB';
      case BankName.dongABank: return 'DAB';
      case BankName.deutscheBank: return 'DB';
      case BankName.commonwealthBank: return 'CBA';
      case BankName.citibank: return 'CITI';
      case BankName.cimb: return 'CIMB';
      case BankName.chaseBank: return 'CHASE';
      case BankName.cb: return 'CB';
      case BankName.cathayBank: return 'CATHAY';
      case BankName.cakeByVpbank: return 'CAKE';
      case BankName.bidv: return 'BIDV';
      case BankName.bidc: return 'BIDC';
      case BankName.baovietBank: return 'BV';
      case BankName.bankOfChina: return 'BOC';
      case BankName.bangkokBank: return 'BBL';
      case BankName.bacABank: return 'BAC';
      case BankName.argibank: return 'ARGIB';
      case BankName.anz: return 'ANZ';
      case BankName.acb: return 'ACB';
    }
  }
}

enum BankLogoStyle { square, inAFrame, horizontalFit }

enum BankName {
  abbank, wooriBank, vpBank, vietinBank, vietcombank, vietCapitalBank,
  vietABank, vib, ubsp, tymeBank, tyme, tpBank, timo, techcombank,
  standardChartered, smfg, shinhanBank, shb, seaBank, scotiabank, scb,
  pvcomBank, publicBank, pgBank, oceanBank, ocb, ncb, napas, namABank,
  msb, mizuho, megaInternationalCommercialBank, mbBank, maybank,
  lienvietPostBank, kienLongBank, kebHanaBank, kb, ivb,
  industrialBankOfKorea, hsbc, hongLeongBank, hdBank, gpBank, eximbank,
  dsb, dongABank, deutscheBank, commonwealthBank, citibank, cimb,
  chaseBank, cb, cathayBank, cakeByVpbank, bidv, bidc, baovietBank,
  bankOfChina, bangkokBank, bacABank, argibank, anz, acb,
}
