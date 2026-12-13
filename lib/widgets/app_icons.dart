// Icon catalogue. iPhone and Mac builds draw Apple's SF Symbols (Apple's
// licence allows them only on Apple platforms); Android, web and desktop draw
// Phosphor. Always render these with [Glyph], not Flutter's Icon widget.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/app_theme.dart';

class AppIcons {
  static IconData _pick(IconData phosphor, IconData sf) => AppTheme.isApple ? sf : phosphor;

  static IconData get arrowClockwiseBold => _pick(PhosphorIconsBold.arrowClockwise, SFIcons.sf_arrow_clockwise);
  static IconData get arrowCounterClockwiseBold => _pick(PhosphorIconsBold.arrowCounterClockwise, SFIcons.sf_arrow_counterclockwise);
  static IconData get arrowLeftBold => _pick(PhosphorIconsBold.arrowLeft, SFIcons.sf_arrow_left);
  static IconData get arrowRightBold => _pick(PhosphorIconsBold.arrowRight, SFIcons.sf_arrow_right);
  static IconData get arrowUpRightBold => _pick(PhosphorIconsBold.arrowUpRight, SFIcons.sf_arrow_up_right);
  static IconData get arrowUpBold => _pick(PhosphorIconsBold.arrowUp, SFIcons.sf_arrow_up);
  static IconData get bell => _pick(PhosphorIconsRegular.bell, SFIcons.sf_bell);
  static IconData get bookOpenFill => _pick(PhosphorIconsFill.bookOpen, SFIcons.sf_book_fill);
  static IconData get bookOpen => _pick(PhosphorIconsRegular.bookOpen, SFIcons.sf_book);
  static IconData get bookOpenTextDuotone => _pick(PhosphorIconsDuotone.bookOpenText, SFIcons.sf_book_fill);
  static IconData get bookmarkSimpleBold => _pick(PhosphorIconsBold.bookmarkSimple, SFIcons.sf_bookmark);
  static IconData get booksDuotone => _pick(PhosphorIconsDuotone.books, SFIcons.sf_books_vertical_fill);
  static IconData get booksFill => _pick(PhosphorIconsFill.books, SFIcons.sf_books_vertical_fill);
  static IconData get books => _pick(PhosphorIconsRegular.books, SFIcons.sf_books_vertical);
  static IconData get briefcaseBold => _pick(PhosphorIconsBold.briefcase, SFIcons.sf_briefcase);
  static IconData get briefcaseDuotone => _pick(PhosphorIconsDuotone.briefcase, SFIcons.sf_briefcase_fill);
  static IconData get calendarBlankDuotone => _pick(PhosphorIconsDuotone.calendarBlank, SFIcons.sf_calendar);
  static IconData get caretDownBold => _pick(PhosphorIconsBold.caretDown, SFIcons.sf_chevron_down);
  static IconData get caretLeftBold => _pick(PhosphorIconsBold.caretLeft, SFIcons.sf_chevron_left);
  static IconData get caretRightBold => _pick(PhosphorIconsBold.caretRight, SFIcons.sf_chevron_right);
  static IconData get cellSignalHighDuotone => _pick(PhosphorIconsDuotone.cellSignalHigh, SFIcons.sf_cellularbars);
  static IconData get chalkboardTeacherDuotone => _pick(PhosphorIconsDuotone.chalkboardTeacher, SFIcons.sf_person_2_fill);
  static IconData get chartBarFill => _pick(PhosphorIconsFill.chartBar, SFIcons.sf_chart_bar_fill);
  static IconData get chartBar => _pick(PhosphorIconsRegular.chartBar, SFIcons.sf_chart_bar);
  static IconData get chartBarDuotone => _pick(PhosphorIconsDuotone.chartBar, SFIcons.sf_chart_bar_fill);
  static IconData get chartLineUpDuotone => _pick(PhosphorIconsDuotone.chartLineUp, SFIcons.sf_chart_line_uptrend_xyaxis);
  static IconData get chartLineUpFill => _pick(PhosphorIconsFill.chartLineUp, SFIcons.sf_chart_line_uptrend_xyaxis);
  static IconData get chartLineUp => _pick(PhosphorIconsRegular.chartLineUp, SFIcons.sf_chart_line_uptrend_xyaxis);
  static IconData get chatsCircleDuotone => _pick(PhosphorIconsDuotone.chatsCircle, SFIcons.sf_bubble_left_and_bubble_right_fill);
  static IconData get chatsCircleFill => _pick(PhosphorIconsFill.chatsCircle, SFIcons.sf_bubble_left_and_bubble_right_fill);
  static IconData get chatsCircle => _pick(PhosphorIconsRegular.chatsCircle, SFIcons.sf_bubble_left_and_bubble_right);
  static IconData get checkBold => _pick(PhosphorIconsBold.check, SFIcons.sf_checkmark);
  static IconData get checkCircleBold => _pick(PhosphorIconsBold.checkCircle, SFIcons.sf_checkmark_circle);
  static IconData get checkCircleDuotone => _pick(PhosphorIconsDuotone.checkCircle, SFIcons.sf_checkmark_circle_fill);
  static IconData get checkCircleFill => _pick(PhosphorIconsFill.checkCircle, SFIcons.sf_checkmark_circle_fill);
  static IconData get circle => _pick(PhosphorIconsRegular.circle, SFIcons.sf_circle);
  static IconData get clockDuotone => _pick(PhosphorIconsDuotone.clock, SFIcons.sf_clock_fill);
  static IconData get clock => _pick(PhosphorIconsRegular.clock, SFIcons.sf_clock);
  static IconData get clockCountdownDuotone => _pick(PhosphorIconsDuotone.clockCountdown, SFIcons.sf_timer);
  static IconData get compassBold => _pick(PhosphorIconsBold.compass, SFIcons.sf_safari);
  static IconData get compassDuotone => _pick(PhosphorIconsDuotone.compass, SFIcons.sf_safari_fill);
  static IconData get cookingPotDuotone => _pick(PhosphorIconsDuotone.cookingPot, SFIcons.sf_fork_knife);
  static IconData get cornersOutBold => _pick(PhosphorIconsBold.cornersOut, SFIcons.sf_arrow_up_left_and_arrow_down_right);
  static IconData get creditCardBold => _pick(PhosphorIconsBold.creditCard, SFIcons.sf_creditcard);
  static IconData get dotsThreeBold => _pick(PhosphorIconsBold.dotsThree, SFIcons.sf_ellipsis);
  static IconData get envelopeSimpleDuotone => _pick(PhosphorIconsDuotone.envelopeSimple, SFIcons.sf_envelope_fill);
  static IconData get eye => _pick(PhosphorIconsRegular.eye, SFIcons.sf_eye);
  static IconData get eyeSlash => _pick(PhosphorIconsRegular.eyeSlash, SFIcons.sf_eye_slash);
  static IconData get filmSlateDuotone => _pick(PhosphorIconsDuotone.filmSlate, SFIcons.sf_film_fill);
  static IconData get firstAidDuotone => _pick(PhosphorIconsDuotone.firstAid, SFIcons.sf_cross_case_fill);
  static IconData get flameFill => _pick(PhosphorIconsFill.flame, SFIcons.sf_flame_fill);
  static IconData get giftDuotone => _pick(PhosphorIconsDuotone.gift, SFIcons.sf_gift_fill);
  static IconData get giftFill => _pick(PhosphorIconsFill.gift, SFIcons.sf_gift_fill);
  static IconData get gift => _pick(PhosphorIconsRegular.gift, SFIcons.sf_gift);
  static IconData get globeDuotone => _pick(PhosphorIconsDuotone.globe, SFIcons.sf_globe);
  static IconData get globeHemisphereEastBold => _pick(PhosphorIconsBold.globeHemisphereEast, SFIcons.sf_globe_asia_australia);
  static IconData get globeHemisphereEastDuotone => _pick(PhosphorIconsDuotone.globeHemisphereEast, SFIcons.sf_globe_asia_australia_fill);
  static IconData get graduationCapDuotone => _pick(PhosphorIconsDuotone.graduationCap, SFIcons.sf_graduationcap_fill);
  static IconData get graduationCapFill => _pick(PhosphorIconsFill.graduationCap, SFIcons.sf_graduationcap_fill);
  static IconData get handWavingFill => _pick(PhosphorIconsFill.handWaving, SFIcons.sf_hand_wave_fill);
  static IconData get hardHatDuotone => _pick(PhosphorIconsDuotone.hardHat, SFIcons.sf_wrench_and_screwdriver_fill);
  static IconData get hourglassMediumDuotone => _pick(PhosphorIconsDuotone.hourglassMedium, SFIcons.sf_hourglass);
  static IconData get hourglassMediumFill => _pick(PhosphorIconsFill.hourglassMedium, SFIcons.sf_hourglass);
  static IconData get houseFill => _pick(PhosphorIconsFill.house, SFIcons.sf_house_fill);
  static IconData get house => _pick(PhosphorIconsRegular.house, SFIcons.sf_house);
  static IconData get infoDuotone => _pick(PhosphorIconsDuotone.info, SFIcons.sf_info_circle_fill);
  static IconData get infoFill => _pick(PhosphorIconsFill.info, SFIcons.sf_info_circle_fill);
  static IconData get lightningFill => _pick(PhosphorIconsFill.lightning, SFIcons.sf_bolt_fill);
  static IconData get listNumbersDuotone => _pick(PhosphorIconsDuotone.listNumbers, SFIcons.sf_list_number);
  static IconData get lockKeyDuotone => _pick(PhosphorIconsDuotone.lockKey, SFIcons.sf_lock_fill);
  static IconData get lockKeyOpenBold => _pick(PhosphorIconsBold.lockKeyOpen, SFIcons.sf_lock_open);
  static IconData get lockOpenDuotone => _pick(PhosphorIconsDuotone.lockOpen, SFIcons.sf_lock_open_fill);
  static IconData get lockSimpleFill => _pick(PhosphorIconsFill.lockSimple, SFIcons.sf_lock_fill);
  static IconData get lockSimple => _pick(PhosphorIconsRegular.lockSimple, SFIcons.sf_lock);
  static IconData get magnifyingGlassBold => _pick(PhosphorIconsBold.magnifyingGlass, SFIcons.sf_magnifyingglass);
  static IconData get magnifyingGlassDuotone => _pick(PhosphorIconsDuotone.magnifyingGlass, SFIcons.sf_magnifyingglass);
  static IconData get notePencil => _pick(PhosphorIconsRegular.notePencil, SFIcons.sf_square_and_pencil);
  static IconData get paperPlaneTiltFill => _pick(PhosphorIconsFill.paperPlaneTilt, SFIcons.sf_paperplane_fill);
  static IconData get pauseFill => _pick(PhosphorIconsFill.pause, SFIcons.sf_pause_fill);
  static IconData get pencilSimpleBold => _pick(PhosphorIconsBold.pencilSimple, SFIcons.sf_pencil);
  static IconData get playFill => _pick(PhosphorIconsFill.play, SFIcons.sf_play_fill);
  static IconData get playCircleFill => _pick(PhosphorIconsFill.playCircle, SFIcons.sf_play_circle_fill);
  static IconData get plusBold => _pick(PhosphorIconsBold.plus, SFIcons.sf_plus);
  static IconData get receiptDuotone => _pick(PhosphorIconsDuotone.receipt, SFIcons.sf_receipt_fill);
  static IconData get rocketLaunchBold => _pick(PhosphorIconsBold.rocketLaunch, SFIcons.sf_paperplane);
  static IconData get rocketLaunchFill => _pick(PhosphorIconsFill.rocketLaunch, SFIcons.sf_paperplane_fill);
  static IconData get sealCheckFill => _pick(PhosphorIconsFill.sealCheck, SFIcons.sf_checkmark_seal_fill);
  static IconData get shieldCheckFill => _pick(PhosphorIconsFill.shieldCheck, SFIcons.sf_checkmark_shield_fill);
  static IconData get signOutBold => _pick(PhosphorIconsBold.signOut, SFIcons.sf_rectangle_portrait_and_arrow_right);
  static IconData get signOutDuotone => _pick(PhosphorIconsDuotone.signOut, SFIcons.sf_rectangle_portrait_and_arrow_right);
  static IconData get sparkleFill => _pick(PhosphorIconsFill.sparkle, SFIcons.sf_sparkles);
  static IconData get sparkle => _pick(PhosphorIconsRegular.sparkle, SFIcons.sf_sparkles);
  static IconData get speakerHighFill => _pick(PhosphorIconsFill.speakerHigh, SFIcons.sf_speaker_wave_2_fill);
  static IconData get squaresFourBold => _pick(PhosphorIconsBold.squaresFour, SFIcons.sf_square_grid_2x2);
  static IconData get squaresFourFill => _pick(PhosphorIconsFill.squaresFour, SFIcons.sf_square_grid_2x2_fill);
  static IconData get squaresFour => _pick(PhosphorIconsRegular.squaresFour, SFIcons.sf_square_grid_2x2);
  static IconData get starFill => _pick(PhosphorIconsFill.star, SFIcons.sf_star_fill);
  static IconData get steeringWheelDuotone => _pick(PhosphorIconsDuotone.steeringWheel, SFIcons.sf_steeringwheel);
  static IconData get targetDuotone => _pick(PhosphorIconsDuotone.target, SFIcons.sf_target);
  static IconData get translateBold => _pick(PhosphorIconsBold.translate, SFIcons.sf_translate);
  static IconData get translateDuotone => _pick(PhosphorIconsDuotone.translate, SFIcons.sf_translate);
  static IconData get trayDuotone => _pick(PhosphorIconsDuotone.tray, SFIcons.sf_tray_fill);
  static IconData get trendUpDuotone => _pick(PhosphorIconsDuotone.trendUp, SFIcons.sf_chart_line_uptrend_xyaxis);
  static IconData get trophyFill => _pick(PhosphorIconsFill.trophy, SFIcons.sf_trophy_fill);
  static IconData get userDuotone => _pick(PhosphorIconsDuotone.user, SFIcons.sf_person_fill);
  static IconData get user => _pick(PhosphorIconsRegular.user, SFIcons.sf_person);
  static IconData get userCircleFill => _pick(PhosphorIconsFill.userCircle, SFIcons.sf_person_crop_circle_fill);
  static IconData get userCircle => _pick(PhosphorIconsRegular.userCircle, SFIcons.sf_person_crop_circle);
  static IconData get videoCameraDuotone => _pick(PhosphorIconsDuotone.videoCamera, SFIcons.sf_video_fill);
  static IconData get warningCircleFill => _pick(PhosphorIconsFill.warningCircle, SFIcons.sf_exclamationmark_circle_fill);
  static IconData get wifiSlashDuotone => _pick(PhosphorIconsDuotone.wifiSlash, SFIcons.sf_wifi_slash);
  static IconData get xCircleBold => _pick(PhosphorIconsBold.xCircle, SFIcons.sf_xmark_circle);
  static IconData get xCircleDuotone => _pick(PhosphorIconsDuotone.xCircle, SFIcons.sf_xmark_circle_fill);
  static IconData get xCircleFill => _pick(PhosphorIconsFill.xCircle, SFIcons.sf_xmark_circle_fill);
  static IconData get clockFill => _pick(PhosphorIconsFill.clock, SFIcons.sf_clock_fill);
  static IconData get notePencilFill => _pick(PhosphorIconsFill.notePencil, SFIcons.sf_square_and_pencil);
  static IconData get listBullets => _pick(PhosphorIconsRegular.listBullets, SFIcons.sf_list_bullet);
}

bool _isSFSymbol(IconData icon) => icon.fontFamilyFallback?.isNotEmpty == true && icon.fontFamilyFallback!.first == 'sf2';

/// Draws an [AppIcons] entry in a square box of [size], whichever icon set
/// the platform uses.
class Glyph extends StatelessWidget {
  const Glyph(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.weight,
    this.duotoneSecondaryOpacity = 0.25,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;

  /// SF Symbols weight; Phosphor icons carry their weight in the icon itself.
  final FontWeight? weight;
  final double duotoneSecondaryOpacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!_isSFSymbol(icon)) {
      return PhosphorIcon(
        icon,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
        duotoneSecondaryOpacity: duotoneSecondaryOpacity,
      );
    }
    // SF symbols lay out like text; keep them in the same square box as an
    // icon and ignore the user's text scaling so rows stay aligned.
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: MediaQuery.withNoTextScaling(
          child: SFIcon(
            icon,
            fontSize: size * 0.84,
            fontWeight: weight ?? FontWeight.w500,
            color: color ?? IconTheme.of(context).color,
            semanticsLabel: semanticLabel,
          ),
        ),
      ),
    );
  }
}
