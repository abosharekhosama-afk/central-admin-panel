import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'package:google_fonts/google_fonts.dart'; // لضمان تناسق الخطوط

class TChipTheme {
  TChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: TColors.grey.withOpacity(0.5),
    labelStyle: GoogleFonts.tajawal(
      color: TColors.black,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: TColors.primary,
    secondarySelectedColor: TColors.primary.withOpacity(
      0.1,
    ), // لون خفيف للخلفية عند الاختيار
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
    checkmarkColor: TColors.white,
    backgroundColor: TColors.lightContainer, // لون هادئ في الحالة العادية
    // شكل الحواف الدائري الحديث
    shape: StadiumBorder(
      side: BorderSide(color: TColors.grey.withOpacity(0.2)),
    ),

    // تأثير الضغط
    pressElevation: 0,
    elevation: 0,
  );

  static ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: TColors.darkerGrey,
    labelStyle: GoogleFonts.tajawal(
      color: TColors.white,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: TColors.primary,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
    checkmarkColor: TColors.white,
    backgroundColor: TColors.darkerGrey.withOpacity(0.5),

    shape: const StadiumBorder(side: BorderSide(color: TColors.darkerGrey)),

    pressElevation: 0,
    elevation: 0,
  );
}

/*
class TChipTheme {
  TChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    checkmarkColor: TColors.white,
    selectedColor: TColors.primary,
    disabledColor: TColors.grey.withOpacity(0.4),
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
    labelStyle: const TextStyle(color: TColors.black),
  );

  static ChipThemeData darkChipTheme = const ChipThemeData(
    checkmarkColor: TColors.white,
    selectedColor: TColors.primary,
    disabledColor: TColors.darkerGrey,
    padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
    labelStyle: TextStyle(color: TColors.white),
  );
}*/
