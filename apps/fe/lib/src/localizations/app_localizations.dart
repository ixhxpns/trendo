import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localizations/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @aIRecommendsImprovements.
  ///
  /// In en, this message translates to:
  /// **'AI recommends improvements, alternative styling options, and accessories.'**
  String get aIRecommendsImprovements;

  /// No description provided for @aIScansYourLook.
  ///
  /// In en, this message translates to:
  /// **'AI Scans Your Look –'**
  String get aIScansYourLook;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @aiIsDoingItsMagic.
  ///
  /// In en, this message translates to:
  /// **'AI is doing it’s magic, little bit more patience please'**
  String get aiIsDoingItsMagic;

  /// No description provided for @adFreeExperience.
  ///
  /// In en, this message translates to:
  /// **'Ad-Free Experience:'**
  String get adFreeExperience;

  /// No description provided for @addAnotherOutfitForToday.
  ///
  /// In en, this message translates to:
  /// **'Add another outfit for today'**
  String get addAnotherOutfitForToday;

  /// No description provided for @addLater.
  ///
  /// In en, this message translates to:
  /// **'Add later'**
  String get addLater;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @addToYourWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Add to your wardrobe'**
  String get addToYourWardrobe;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// No description provided for @afterTrialEnds.
  ///
  /// In en, this message translates to:
  /// **'14-days free trial, then \$10.99/month. Auto-renews until canceled. Cancel anytime in your account settings. No charge if canceled during trial.'**
  String get afterTrialEnds;

  /// No description provided for @ageCannotBeLessThanZero.
  ///
  /// In en, this message translates to:
  /// **'Age cannot be less than 0'**
  String get ageCannotBeLessThanZero;

  /// No description provided for @aiOutfitFeedback.
  ///
  /// In en, this message translates to:
  /// **'AI Outfit Feedback:'**
  String get aiOutfitFeedback;

  /// No description provided for @aiStylist.
  ///
  /// In en, this message translates to:
  /// **'AI-stylist'**
  String get aiStylist;

  /// No description provided for @allClothes.
  ///
  /// In en, this message translates to:
  /// **'All clothes'**
  String get allClothes;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get allItems;

  /// No description provided for @allOutfits.
  ///
  /// In en, this message translates to:
  /// **'All outfits'**
  String get allOutfits;

  /// No description provided for @alreadyUser.
  ///
  /// In en, this message translates to:
  /// **'Already a user?'**
  String get alreadyUser;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing'**
  String get analyzing;

  /// No description provided for @anyConcerns.
  ///
  /// In en, this message translates to:
  /// **'Any concerns'**
  String get anyConcerns;

  /// No description provided for @anyCulturalClothingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Any cultural clothing preferences?'**
  String get anyCulturalClothingPreferences;

  /// No description provided for @anyFavoriteCharactersOrThemes.
  ///
  /// In en, this message translates to:
  /// **'Any favorite characters or themes?'**
  String get anyFavoriteCharactersOrThemes;

  /// No description provided for @areYouSureToDeleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete profile? You will not be able to restore it.'**
  String get areYouSureToDeleteProfile;

  /// No description provided for @areYouSureToLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get areYouSureToLogout;

  /// No description provided for @backOnLine.
  ///
  /// In en, this message translates to:
  /// **'Back on line'**
  String get backOnLine;

  /// No description provided for @bestAIModel.
  ///
  /// In en, this message translates to:
  /// **'Best AI Model:'**
  String get bestAIModel;

  /// No description provided for @betterAIModel.
  ///
  /// In en, this message translates to:
  /// **'Better AI model'**
  String get betterAIModel;

  /// No description provided for @bodyType.
  ///
  /// In en, this message translates to:
  /// **'Body type'**
  String get bodyType;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @brandsYouWantUsToRecommend.
  ///
  /// In en, this message translates to:
  /// **'Brands you want us to recommend'**
  String get brandsYouWantUsToRecommend;

  /// No description provided for @bringBackForgottenPieces.
  ///
  /// In en, this message translates to:
  /// **'Bring back forgotten pieces'**
  String get bringBackForgottenPieces;

  /// No description provided for @butStyleIsAboutDiscovery.
  ///
  /// In en, this message translates to:
  /// **'But style is about discovery! Try a different angle or a similar item.'**
  String get butStyleIsAboutDiscovery;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelProPlan.
  ///
  /// In en, this message translates to:
  /// **'Cancel my Pro plan'**
  String get cancelProPlan;

  /// No description provided for @captureYourOutfitOrUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Capture your outfit or upload an existing image.'**
  String get captureYourOutfitOrUploadImage;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @changeAccount.
  ///
  /// In en, this message translates to:
  /// **'Change account'**
  String get changeAccount;

  /// No description provided for @changeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change avatar'**
  String get changeAvatar;

  /// No description provided for @checkNewOutfit.
  ///
  /// In en, this message translates to:
  /// **'Check new outfit'**
  String get checkNewOutfit;

  /// No description provided for @checkingYourOutfit.
  ///
  /// In en, this message translates to:
  /// **'We’re checking your outfit out!'**
  String get checkingYourOutfit;

  /// No description provided for @childAge.
  ///
  /// In en, this message translates to:
  /// **'Child\'s age'**
  String get childAge;

  /// No description provided for @childGender.
  ///
  /// In en, this message translates to:
  /// **'Child\'s gender'**
  String get childGender;

  /// No description provided for @childsAccount.
  ///
  /// In en, this message translates to:
  /// **'Child\'s account'**
  String get childsAccount;

  /// No description provided for @childsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Child’s preferences'**
  String get childsPreferences;

  /// No description provided for @childsProfile.
  ///
  /// In en, this message translates to:
  /// **'Child’s Profile:'**
  String get childsProfile;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @chooseItemsToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose items to continue'**
  String get chooseItemsToContinue;

  /// No description provided for @chooseOneOfYours.
  ///
  /// In en, this message translates to:
  /// **'Choose one of yours'**
  String get chooseOneOfYours;

  /// No description provided for @chooseThisOutfit.
  ///
  /// In en, this message translates to:
  /// **'Choose this outfit'**
  String get chooseThisOutfit;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @codeIsntCorrect.
  ///
  /// In en, this message translates to:
  /// **'The code isn’t correct. Please try again.'**
  String get codeIsntCorrect;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @colorPatternInsights.
  ///
  /// In en, this message translates to:
  /// **'Color pattern insights'**
  String get colorPatternInsights;

  /// No description provided for @colorType.
  ///
  /// In en, this message translates to:
  /// **'Color type'**
  String get colorType;

  /// No description provided for @colors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get colors;

  /// No description provided for @colorsToAvoid.
  ///
  /// In en, this message translates to:
  /// **'Colors to avoid'**
  String get colorsToAvoid;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @couldntFindMatch.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a match'**
  String get couldntFindMatch;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @createChildAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a child’s account'**
  String get createChildAccount;

  /// No description provided for @createNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get createNewPassword;

  /// No description provided for @createOutfitWithIt.
  ///
  /// In en, this message translates to:
  /// **'Create an outfit with it'**
  String get createOutfitWithIt;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPassword;

  /// No description provided for @culturalPreferences.
  ///
  /// In en, this message translates to:
  /// **'Cultural preferences'**
  String get culturalPreferences;

  /// No description provided for @currentAccount.
  ///
  /// In en, this message translates to:
  /// **'Current account'**
  String get currentAccount;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfile;

  /// No description provided for @deleteThisItem.
  ///
  /// In en, this message translates to:
  /// **'Delete this item'**
  String get deleteThisItem;

  /// No description provided for @deleteThisOutfit.
  ///
  /// In en, this message translates to:
  /// **'Delete this outfit'**
  String get deleteThisOutfit;

  /// No description provided for @deleteThisOutfitCheck.
  ///
  /// In en, this message translates to:
  /// **'Delete this outfit check'**
  String get deleteThisOutfitCheck;

  /// No description provided for @deletingOutfit.
  ///
  /// In en, this message translates to:
  /// **'Deleting outfit'**
  String get deletingOutfit;

  /// No description provided for @designedForYou.
  ///
  /// In en, this message translates to:
  /// **'Designed for You, Defined by AI'**
  String get designedForYou;

  /// No description provided for @discoverCuratedShoppingSuggestions.
  ///
  /// In en, this message translates to:
  /// **' Discover curated shopping suggestions to enhance your wardrobe.'**
  String get discoverCuratedShoppingSuggestions;

  /// No description provided for @discoverYourChildStyle.
  ///
  /// In en, this message translates to:
  /// **'Discover your child’s style with our Trendo Pro version'**
  String get discoverYourChildStyle;

  /// No description provided for @dontChooseAnyIfYouAreOpenToAllColors.
  ///
  /// In en, this message translates to:
  /// **'Don’t choose any if you are open to all colors'**
  String get dontChooseAnyIfYouAreOpenToAllColors;

  /// No description provided for @dontUseAppEnough.
  ///
  /// In en, this message translates to:
  /// **'I don’t use the app enough.'**
  String get dontUseAppEnough;

  /// No description provided for @dressCode.
  ///
  /// In en, this message translates to:
  /// **'Dress code'**
  String get dressCode;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @editItems.
  ///
  /// In en, this message translates to:
  /// **'Edit items'**
  String get editItems;

  /// No description provided for @editThisOutfit.
  ///
  /// In en, this message translates to:
  /// **'Edit this outfit'**
  String get editThisOutfit;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enjoyAdFreeExperience.
  ///
  /// In en, this message translates to:
  /// **'Enjoy an ad-free experience, focused entirely on your style.'**
  String get enjoyAdFreeExperience;

  /// No description provided for @enjoyUninterrupted.
  ///
  /// In en, this message translates to:
  /// **' Enjoy uninterrupted, focused browsing.'**
  String get enjoyUninterrupted;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @enterTheirAge.
  ///
  /// In en, this message translates to:
  /// **'Enter their age'**
  String get enterTheirAge;

  /// No description provided for @enterTheirName.
  ///
  /// In en, this message translates to:
  /// **'Enter their name'**
  String get enterTheirName;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterYourFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourFirstName;

  /// No description provided for @enterYourHeight.
  ///
  /// In en, this message translates to:
  /// **'Enter your height in cm'**
  String get enterYourHeight;

  /// No description provided for @enterYourLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get enterYourLastName;

  /// No description provided for @eventDuration.
  ///
  /// In en, this message translates to:
  /// **'Event duration'**
  String get eventDuration;

  /// No description provided for @experiencingTechnicalIssues.
  ///
  /// In en, this message translates to:
  /// **'I’m experiencing technical issues.'**
  String get experiencingTechnicalIssues;

  /// No description provided for @exploreCombinations.
  ///
  /// In en, this message translates to:
  /// **'Explore combinations'**
  String get exploreCombinations;

  /// No description provided for @exploreEndlessFashionInspiration.
  ///
  /// In en, this message translates to:
  /// **' Explore endless fashion inspiration to enhance your style.'**
  String get exploreEndlessFashionInspiration;

  /// No description provided for @eyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get eyes;

  /// No description provided for @favouriteAesthetic.
  ///
  /// In en, this message translates to:
  /// **'Favourite aesthetic'**
  String get favouriteAesthetic;

  /// No description provided for @favouriteColorRecently.
  ///
  /// In en, this message translates to:
  /// **'Favourite color recently'**
  String get favouriteColorRecently;

  /// No description provided for @findOutMoreAboutYourItems.
  ///
  /// In en, this message translates to:
  /// **'Find out more about your items'**
  String get findOutMoreAboutYourItems;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @fitProportionFeedback.
  ///
  /// In en, this message translates to:
  /// **'Fit proportion feedback'**
  String get fitProportionFeedback;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYou;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgottenWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Forgotten wardrobe'**
  String get forgottenWardrobe;

  /// No description provided for @foundAnotherApp.
  ///
  /// In en, this message translates to:
  /// **'I found another app I like better.'**
  String get foundAnotherApp;

  /// No description provided for @freeVersionEnough.
  ///
  /// In en, this message translates to:
  /// **'The free version is enough for me.'**
  String get freeVersionEnough;

  /// No description provided for @fullLengthPhoto.
  ///
  /// In en, this message translates to:
  /// **'Full-length photo'**
  String get fullLengthPhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @generatingOutfit.
  ///
  /// In en, this message translates to:
  /// **'Generating outfit'**
  String get generatingOutfit;

  /// No description provided for @getAccurateFashionRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Get accurate fashion recommendations from more than 10 sources.'**
  String get getAccurateFashionRecommendations;

  /// No description provided for @getFeedbackOutfitBalance.
  ///
  /// In en, this message translates to:
  /// **'Get feedback on outfit balance, color coordination, and trend alignment.'**
  String get getFeedbackOutfitBalance;

  /// No description provided for @getMostAccuratePersonalized.
  ///
  /// In en, this message translates to:
  /// **' Get the most accurate and personalized fashion recommendations.'**
  String get getMostAccuratePersonalized;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google Sign In was cancelled'**
  String get googleSignInCancelled;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @hairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair color'**
  String get hairColor;

  /// No description provided for @haveDoubtsAboutYourOutfit.
  ///
  /// In en, this message translates to:
  /// **'Have doubts about your outfit?'**
  String get haveDoubtsAboutYourOutfit;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @howOutfitCheckWorks.
  ///
  /// In en, this message translates to:
  /// **'How outfit check works?'**
  String get howOutfitCheckWorks;

  /// No description provided for @iWillDoItLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it later'**
  String get iWillDoItLater;

  /// No description provided for @ifYouSaveGetBackLater.
  ///
  /// In en, this message translates to:
  /// **'If you save, you’ll be able to get back to this summary later'**
  String get ifYouSaveGetBackLater;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @inspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get inspiration;

  /// No description provided for @inspirationSearch.
  ///
  /// In en, this message translates to:
  /// **'Inspiration Search:'**
  String get inspirationSearch;

  /// No description provided for @inspirationSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search your type of outfit'**
  String get inspirationSearchPlaceholder;

  /// No description provided for @instantInsights.
  ///
  /// In en, this message translates to:
  /// **'Instant Insights –'**
  String get instantInsights;

  /// No description provided for @itemDescription.
  ///
  /// In en, this message translates to:
  /// **'Item description'**
  String get itemDescription;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @itemsOnYou.
  ///
  /// In en, this message translates to:
  /// **'Items on you:'**
  String get itemsOnYou;

  /// No description provided for @itemsThatFillMissingPieces.
  ///
  /// In en, this message translates to:
  /// **'Items that fill missing pieces in your collection'**
  String get itemsThatFillMissingPieces;

  /// No description provided for @itsInYourWardrobeNow.
  ///
  /// In en, this message translates to:
  /// **'It’s in your wardrobe now.'**
  String get itsInYourWardrobeNow;

  /// No description provided for @itsTimToSetPreferences.
  ///
  /// In en, this message translates to:
  /// **'Now it’s time to set up preferences'**
  String get itsTimToSetPreferences;

  /// No description provided for @itsTimToSetYourPreferences.
  ///
  /// In en, this message translates to:
  /// **'Now it’s time to set up your preferences'**
  String get itsTimToSetYourPreferences;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get learnMore;

  /// No description provided for @leastWornStyle.
  ///
  /// In en, this message translates to:
  /// **'Least worn style'**
  String get leastWornStyle;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let’s go!'**
  String get letsGo;

  /// No description provided for @lifestyleNeeds.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle needs'**
  String get lifestyleNeeds;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @logInHere.
  ///
  /// In en, this message translates to:
  /// **'Log in here'**
  String get logInHere;

  /// No description provided for @logInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Log in with Apple'**
  String get logInWithApple;

  /// No description provided for @logInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Log in with Email'**
  String get logInWithEmail;

  /// No description provided for @logInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Log in with Google'**
  String get logInWithGoogle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @loginToUnlockExperienceApp.
  ///
  /// In en, this message translates to:
  /// **'Log in to unlock the full experience of the app.'**
  String get loginToUnlockExperienceApp;

  /// No description provided for @mix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get mix;

  /// No description provided for @mixAndMatchYourWardrobe.
  ///
  /// In en, this message translates to:
  /// **' Mix and match your wardrobe to create stylish outfits.'**
  String get mixAndMatchYourWardrobe;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @mostWornColor.
  ///
  /// In en, this message translates to:
  /// **'Most worn color'**
  String get mostWornColor;

  /// No description provided for @mostWornStyle.
  ///
  /// In en, this message translates to:
  /// **'Most worn style'**
  String get mostWornStyle;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameLastName.
  ///
  /// In en, this message translates to:
  /// **'Name Last name'**
  String get nameLastName;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get newItem;

  /// No description provided for @newOutfit.
  ///
  /// In en, this message translates to:
  /// **'New outfit'**
  String get newOutfit;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @new_.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get new_;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @noAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get noAds;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get noThanks;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @occasion.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get occasion;

  /// No description provided for @okayThanks.
  ///
  /// In en, this message translates to:
  /// **'Okay, thanks'**
  String get okayThanks;

  /// No description provided for @oneLowercaseLetter.
  ///
  /// In en, this message translates to:
  /// **' • 1 lowercase letter (a-z)'**
  String get oneLowercaseLetter;

  /// No description provided for @oneNumber.
  ///
  /// In en, this message translates to:
  /// **' • 1 number (0-9)'**
  String get oneNumber;

  /// No description provided for @oneSpecialCharacter.
  ///
  /// In en, this message translates to:
  /// **' • 1 special character (!, @, #, \\\$, %, ^, &, *)'**
  String get oneSpecialCharacter;

  /// No description provided for @oneUppercaseLetter.
  ///
  /// In en, this message translates to:
  /// **' • 1 uppercase letter (A-Z)'**
  String get oneUppercaseLetter;

  /// No description provided for @orChooseFromBasics.
  ///
  /// In en, this message translates to:
  /// **'or choose from the basics'**
  String get orChooseFromBasics;

  /// No description provided for @organizeManageYourClosetDigitally.
  ///
  /// In en, this message translates to:
  /// **' Organize and manage your closet digitally.'**
  String get organizeManageYourClosetDigitally;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @otherBrands.
  ///
  /// In en, this message translates to:
  /// **'Other brands'**
  String get otherBrands;

  /// No description provided for @ourFashionAIAnalyzes.
  ///
  /// In en, this message translates to:
  /// **'Our advanced fashion AI analyzes colors, style, proportions, and fit.'**
  String get ourFashionAIAnalyzes;

  /// No description provided for @outfitCheck.
  ///
  /// In en, this message translates to:
  /// **'Outfit check'**
  String get outfitCheck;

  /// No description provided for @outfitCreation.
  ///
  /// In en, this message translates to:
  /// **'Outfit Creation:'**
  String get outfitCreation;

  /// No description provided for @outfitPlanning.
  ///
  /// In en, this message translates to:
  /// **'Outfit Planning:'**
  String get outfitPlanning;

  /// No description provided for @outfits.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get outfits;

  /// No description provided for @outfitsWithThisItem.
  ///
  /// In en, this message translates to:
  /// **'Outfits with this item'**
  String get outfitsWithThisItem;

  /// No description provided for @overallFeedback.
  ///
  /// In en, this message translates to:
  /// **'Overall Feedback'**
  String get overallFeedback;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Password change failed'**
  String get passwordChangeFailed;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @passwordShouldIncludeOneLowercaseLetter.
  ///
  /// In en, this message translates to:
  /// **'Password should include 1 lowercase letter'**
  String get passwordShouldIncludeOneLowercaseLetter;

  /// No description provided for @passwordShouldIncludeOneNumber.
  ///
  /// In en, this message translates to:
  /// **'Password should include 1 number'**
  String get passwordShouldIncludeOneNumber;

  /// No description provided for @passwordShouldIncludeOneSpecialCharacter.
  ///
  /// In en, this message translates to:
  /// **'Password should include 1 special character'**
  String get passwordShouldIncludeOneSpecialCharacter;

  /// No description provided for @passwordShouldIncludeOneUppercaseLetter.
  ///
  /// In en, this message translates to:
  /// **'Password should include 1 uppercase letter'**
  String get passwordShouldIncludeOneUppercaseLetter;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get pattern;

  /// No description provided for @patterns.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get patterns;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @personalizedStylePreview.
  ///
  /// In en, this message translates to:
  /// **'Personalized Style Preview'**
  String get personalizedStylePreview;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @planOutfitFor.
  ///
  /// In en, this message translates to:
  /// **'Plan an outfit for'**
  String get planOutfitFor;

  /// No description provided for @planYourLooksAhead.
  ///
  /// In en, this message translates to:
  /// **' Plan your looks ahead of time for any occasion.'**
  String get planYourLooksAhead;

  /// No description provided for @pleaseChooseSomething.
  ///
  /// In en, this message translates to:
  /// **'Please, choose something'**
  String get pleaseChooseSomething;

  /// No description provided for @pleaseDontCloseWhileLoading.
  ///
  /// In en, this message translates to:
  /// **'Please don’t close while it’s loading'**
  String get pleaseDontCloseWhileLoading;

  /// No description provided for @pleaseSpecify.
  ///
  /// In en, this message translates to:
  /// **'Please specify'**
  String get pleaseSpecify;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get pleaseWait;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @preferredCharactersOrThemes.
  ///
  /// In en, this message translates to:
  /// **'Preferred characters or themes'**
  String get preferredCharactersOrThemes;

  /// No description provided for @preferredClothingStyle.
  ///
  /// In en, this message translates to:
  /// **'Preferred clothing style'**
  String get preferredClothingStyle;

  /// No description provided for @preferredColorsAndPatterns.
  ///
  /// In en, this message translates to:
  /// **'Preferred colors and patterns'**
  String get preferredColorsAndPatterns;

  /// No description provided for @priceTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The price is too high.'**
  String get priceTooHigh;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @proPlanGivesYou.
  ///
  /// In en, this message translates to:
  /// **'You have a Pro plan and that’s what it gives you'**
  String get proPlanGivesYou;

  /// No description provided for @proVersion.
  ///
  /// In en, this message translates to:
  /// **'Pro Version'**
  String get proVersion;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Profile & Preferences'**
  String get profilePreferences;

  /// No description provided for @rateReview.
  ///
  /// In en, this message translates to:
  /// **'Rate & Review'**
  String get rateReview;

  /// No description provided for @receivePersonalizedOutfitFeedback.
  ///
  /// In en, this message translates to:
  /// **' Receive personalized outfit feedback from our AI.'**
  String get receivePersonalizedOutfitFeedback;

  /// No description provided for @recommendationsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The AI recommendations don’t match my style.'**
  String get recommendationsDontMatch;

  /// No description provided for @removeAds.
  ///
  /// In en, this message translates to:
  /// **'Remove the ads'**
  String get removeAds;

  /// No description provided for @replaceOutfit.
  ///
  /// In en, this message translates to:
  /// **'Replace the outfit'**
  String get replaceOutfit;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredField;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveThisOutfitCheck.
  ///
  /// In en, this message translates to:
  /// **'Save this outfit check?'**
  String get saveThisOutfitCheck;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @savingOutfit.
  ///
  /// In en, this message translates to:
  /// **'Saving outfit'**
  String get savingOutfit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @seeAllDates.
  ///
  /// In en, this message translates to:
  /// **'See all dates'**
  String get seeAllDates;

  /// No description provided for @seeIfOutfitMatchesWeather.
  ///
  /// In en, this message translates to:
  /// **'See if your outfit matches the day’s weather or a planned event.'**
  String get seeIfOutfitMatchesWeather;

  /// No description provided for @sendCodeToEmail.
  ///
  /// In en, this message translates to:
  /// **'Send a code to my email'**
  String get sendCodeToEmail;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @setChildAccount.
  ///
  /// In en, this message translates to:
  /// **'Set child\'s account'**
  String get setChildAccount;

  /// No description provided for @setThisAccount.
  ///
  /// In en, this message translates to:
  /// **'Set this account'**
  String get setThisAccount;

  /// No description provided for @settingChildAccount.
  ///
  /// In en, this message translates to:
  /// **'Setting child’s account'**
  String get settingChildAccount;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shareReason.
  ///
  /// In en, this message translates to:
  /// **'Share a reason why you are canceling Trendo Pro'**
  String get shareReason;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @shoppingTwoDots.
  ///
  /// In en, this message translates to:
  /// **'Shopping:'**
  String get shoppingTwoDots;

  /// No description provided for @showYourOutfit.
  ///
  /// In en, this message translates to:
  /// **'Show your outfit to our AI-stylist and receive feedback in a wink!'**
  String get showYourOutfit;

  /// No description provided for @skin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get skin;

  /// No description provided for @slowInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Slow internet connection'**
  String get slowInternetConnection;

  /// No description provided for @smartSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Smart Suggestions –'**
  String get smartSuggestions;

  /// No description provided for @snapOrUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Snap or Upload a Photo –'**
  String get snapOrUploadPhoto;

  /// No description provided for @soAIGeneratesOutfitsWithYourFeatures.
  ///
  /// In en, this message translates to:
  /// **'so AI generates outfits with your features'**
  String get soAIGeneratesOutfitsWithYourFeatures;

  /// No description provided for @soSad.
  ///
  /// In en, this message translates to:
  /// **'We’re so sad to see you go'**
  String get soSad;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @somethingWentWrongTryLater.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, try again later.'**
  String get somethingWentWrongTryLater;

  /// No description provided for @specificDate.
  ///
  /// In en, this message translates to:
  /// **'Specific date'**
  String get specificDate;

  /// No description provided for @specificEvent.
  ///
  /// In en, this message translates to:
  /// **'Specific event'**
  String get specificEvent;

  /// No description provided for @startAdjustingMyPreferences.
  ///
  /// In en, this message translates to:
  /// **'Start adjusting my preferences'**
  String get startAdjustingMyPreferences;

  /// No description provided for @startExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get startExploring;

  /// No description provided for @startFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Start 14-days free trial'**
  String get startFreeTrial;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @stayTrendoPro.
  ///
  /// In en, this message translates to:
  /// **'Stay with Trendo Pro'**
  String get stayTrendoPro;

  /// No description provided for @styleAestheticAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Style aesthetic analysis'**
  String get styleAestheticAnalysis;

  /// No description provided for @styles.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get styles;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @switchingToAnotherProfile.
  ///
  /// In en, this message translates to:
  /// **'Switching to another profile'**
  String get switchingToAnotherProfile;

  /// No description provided for @tailorAppYourChild.
  ///
  /// In en, this message translates to:
  /// **' Tailor the app to your child\'s preferences for a family-friendly experience.'**
  String get tailorAppYourChild;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get thankYou;

  /// No description provided for @theTrendoProPackageGivesYouAccessBest.
  ///
  /// In en, this message translates to:
  /// **'The Trendo Pro Package gives you access to the best AI model, an ad-free experience, and the ability to create a child’s profile for tailored recommendations.'**
  String get theTrendoProPackageGivesYouAccessBest;

  /// No description provided for @theyInYourWardrobeNow.
  ///
  /// In en, this message translates to:
  /// **'They are in your wardrobe now'**
  String get theyInYourWardrobeNow;

  /// No description provided for @thisMayTakeUpTo30Seconds.
  ///
  /// In en, this message translates to:
  /// **'This may take up to 30 seconds, please don’t close the window'**
  String get thisMayTakeUpTo30Seconds;

  /// No description provided for @tipsTricks.
  ///
  /// In en, this message translates to:
  /// **'Tips & Tricks'**
  String get tipsTricks;

  /// No description provided for @toElevateYourStyle.
  ///
  /// In en, this message translates to:
  /// **'to elevate your style'**
  String get toElevateYourStyle;

  /// No description provided for @trendoPro.
  ///
  /// In en, this message translates to:
  /// **'Trendo Pro'**
  String get trendoPro;

  /// No description provided for @tryItOut.
  ///
  /// In en, this message translates to:
  /// **'Try it out'**
  String get tryItOut;

  /// No description provided for @tryNewCombinations.
  ///
  /// In en, this message translates to:
  /// **'Try new combinations'**
  String get tryNewCombinations;

  /// No description provided for @tryOutfitCheck.
  ///
  /// In en, this message translates to:
  /// **'Try outfit check'**
  String get tryOutfitCheck;

  /// No description provided for @unblockAllInsights.
  ///
  /// In en, this message translates to:
  /// **'Unblock all insights'**
  String get unblockAllInsights;

  /// No description provided for @upgradeToElevateYourStyle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to elevate your style and confidence'**
  String get upgradeToElevateYourStyle;

  /// No description provided for @uploadFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Upload from gallery'**
  String get uploadFromGallery;

  /// No description provided for @uploadFullLengthPhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload a full-length photo, and our AI will show you how the looks fit on your body. This way, you’ll get a clearer idea of your outfit and how everything comes together.'**
  String get uploadFullLengthPhotoDescription;

  /// No description provided for @uploadYourFullLengthPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload your full-length photo'**
  String get uploadYourFullLengthPhoto;

  /// No description provided for @useWholeWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Use whole wardrobe'**
  String get useWholeWardrobe;

  /// No description provided for @wardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get wardrobe;

  /// No description provided for @wardrobeMatch.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe Match'**
  String get wardrobeMatch;

  /// No description provided for @wardrobeTwoDots.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe:'**
  String get wardrobeTwoDots;

  /// No description provided for @weAlreadyChoseRecommendedOptions.
  ///
  /// In en, this message translates to:
  /// **'We already chose recommended options for your color type. You can add more or leave it as is.'**
  String get weAlreadyChoseRecommendedOptions;

  /// No description provided for @weCouldntCompleteThat.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t complete that, give it another shot later.'**
  String get weCouldntCompleteThat;

  /// No description provided for @weHaveSentCode.
  ///
  /// In en, this message translates to:
  /// **'We’ve sent the code!'**
  String get weHaveSentCode;

  /// No description provided for @wears.
  ///
  /// In en, this message translates to:
  /// **'Wears'**
  String get wears;

  /// No description provided for @weatherOccasionCheck.
  ///
  /// In en, this message translates to:
  /// **'Weather & Occasion Check –'**
  String get weatherOccasionCheck;

  /// No description provided for @weatherOccasionSuitability.
  ///
  /// In en, this message translates to:
  /// **'Weather occasion suitability'**
  String get weatherOccasionSuitability;

  /// No description provided for @welcomeTrendoPro.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Trendo Pro!'**
  String get welcomeTrendoPro;

  /// No description provided for @whatAreYourLifestyleNeeds.
  ///
  /// In en, this message translates to:
  /// **'What are your lifestyle needs?'**
  String get whatAreYourLifestyleNeeds;

  /// No description provided for @whatColorsWouldYouLikeAvoid.
  ///
  /// In en, this message translates to:
  /// **'What colors would you like to avoid?'**
  String get whatColorsWouldYouLikeAvoid;

  /// No description provided for @whatSuitThisLook.
  ///
  /// In en, this message translates to:
  /// **'What’d suit this look'**
  String get whatSuitThisLook;

  /// No description provided for @whatYouGetWithProVersion.
  ///
  /// In en, this message translates to:
  /// **'What you get with the Pro version'**
  String get whatYouGetWithProVersion;

  /// No description provided for @whatYouWearLeast.
  ///
  /// In en, this message translates to:
  /// **'What you wear the least'**
  String get whatYouWearLeast;

  /// No description provided for @whatYouWearMost.
  ///
  /// In en, this message translates to:
  /// **'What you wear the most'**
  String get whatYouWearMost;

  /// No description provided for @whatYourAesthetic.
  ///
  /// In en, this message translates to:
  /// **'What is your aesthetic?'**
  String get whatYourAesthetic;

  /// No description provided for @whatYourBodyType.
  ///
  /// In en, this message translates to:
  /// **'What is your body type?'**
  String get whatYourBodyType;

  /// No description provided for @whatYourColorType.
  ///
  /// In en, this message translates to:
  /// **'What is your color type?'**
  String get whatYourColorType;

  /// No description provided for @whatYourFavouriteColorsPatterns.
  ///
  /// In en, this message translates to:
  /// **'What are your favourite colors and patterns?'**
  String get whatYourFavouriteColorsPatterns;

  /// No description provided for @whatYourPreferredClothingStyle.
  ///
  /// In en, this message translates to:
  /// **'What is your preferred clothing style?'**
  String get whatYourPreferredClothingStyle;

  /// No description provided for @whatsYourChildName.
  ///
  /// In en, this message translates to:
  /// **'What’s your child’s name or nickname?'**
  String get whatsYourChildName;

  /// No description provided for @whichBrandsWouldYouLikeSeeRecommendationsFrom.
  ///
  /// In en, this message translates to:
  /// **'Which brands would you like to see recommendations from?'**
  String get whichBrandsWouldYouLikeSeeRecommendationsFrom;

  /// No description provided for @whichSubstyleDoYouFeelMostConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Which substyle do you feel most connected to?'**
  String get whichSubstyleDoYouFeelMostConnectedTo;

  /// No description provided for @wrongEmailFormat.
  ///
  /// In en, this message translates to:
  /// **'Wrong email format'**
  String get wrongEmailFormat;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @youAddedNewOutfit.
  ///
  /// In en, this message translates to:
  /// **'You added a new outfit!'**
  String get youAddedNewOutfit;

  /// No description provided for @youAddedNewOutfitFor.
  ///
  /// In en, this message translates to:
  /// **'You added a new outfit for'**
  String get youAddedNewOutfitFor;

  /// No description provided for @youCanChangePreferencesInChildSettings.
  ///
  /// In en, this message translates to:
  /// **'Your can change all the preferences in their Account settings.'**
  String get youCanChangePreferencesInChildSettings;

  /// No description provided for @youCanChangePreferencesInSettings.
  ///
  /// In en, this message translates to:
  /// **'Your can change all the preferences in the Account settings.'**
  String get youCanChangePreferencesInSettings;

  /// No description provided for @youCanSearchByImage.
  ///
  /// In en, this message translates to:
  /// **'You can search by image — just take a photo of the clothing item or upload one from your gallery.'**
  String get youCanSearchByImage;

  /// No description provided for @youCannotDoThisSubscriptionExpired.
  ///
  /// In en, this message translates to:
  /// **'You cannot do this because your subscription has expired.'**
  String get youCannotDoThisSubscriptionExpired;

  /// No description provided for @youHaveFullAccess.
  ///
  /// In en, this message translates to:
  /// **'You now have full access to the best AI recommendations, ad-free browsing, and exclusive fashion tools. Get ready to elevate your style like never before!'**
  String get youHaveFullAccess;

  /// No description provided for @youHaventWornItIn60Days.
  ///
  /// In en, this message translates to:
  /// **'You haven’t worn it in 60 days'**
  String get youHaventWornItIn60Days;

  /// No description provided for @youPro.
  ///
  /// In en, this message translates to:
  /// **'You’re Pro'**
  String get youPro;

  /// No description provided for @youWoreThisLook.
  ///
  /// In en, this message translates to:
  /// **'You wore this look'**
  String get youWoreThisLook;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @yourOutfitDeletedFromCalendar.
  ///
  /// In en, this message translates to:
  /// **'Your outfit has been deleted from the calendar'**
  String get yourOutfitDeletedFromCalendar;

  /// No description provided for @yourPasswordUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated successfully.'**
  String get yourPasswordUpdatedSuccessfully;

  /// No description provided for @yourPreferences.
  ///
  /// In en, this message translates to:
  /// **'Your preferences'**
  String get yourPreferences;

  /// No description provided for @yourSessionIsExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session is expired. Please log in'**
  String get yourSessionIsExpired;

  /// No description provided for @yourTrendoProBenefitsStayActive.
  ///
  /// In en, this message translates to:
  /// **'Your Trendo Pro benefits stay active until the end of your billing period. Come back anytime to enjoy top AI recommendations, ad-free browsing, and exclusive fashion features!'**
  String get yourTrendoProBenefitsStayActive;

  /// No description provided for @certainTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 time} other {{count} times}}'**
  String certainTimes(num count);

  /// No description provided for @addNewItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Add 1 new item} other {Add {count} new items}}'**
  String addNewItems(num count);

  /// No description provided for @youAddedNewItems.
  ///
  /// In en, this message translates to:
  /// **'{number, plural, =1 {You added 1 new item} other {You added {number} new items}}'**
  String youAddedNewItems(num number);

  /// No description provided for @continueWithItems.
  ///
  /// In en, this message translates to:
  /// **'Continue with {number} items'**
  String continueWithItems(Object number);

  /// No description provided for @chooseUpOptions.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {number} options'**
  String chooseUpOptions(Object number);

  /// No description provided for @weHaveCreatedYourAccount.
  ///
  /// In en, this message translates to:
  /// **'{userName}, we\'ve created your account!'**
  String weHaveCreatedYourAccount(Object userName);

  /// No description provided for @weHaveCreatedChildAccount.
  ///
  /// In en, this message translates to:
  /// **'{parentName}, we\'ve created {childName}\'s account!'**
  String weHaveCreatedChildAccount(Object childName, Object parentName);

  /// No description provided for @pleaseCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Please, check {email}'**
  String pleaseCheckEmail(Object email);

  /// No description provided for @weHaveSentVerificationCodeEmail.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification code {email}. Please check your inbox (and spam folder, just in case).'**
  String weHaveSentVerificationCodeEmail(Object email);

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String fieldRequired(Object field);

  /// No description provided for @passwordMustBeCharactersLong.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least {counter} characters'**
  String passwordMustBeCharactersLong(Object counter);

  /// No description provided for @passwordMustBeCharactersLongShouldInclude.
  ///
  /// In en, this message translates to:
  /// **'The password must be at least {counter} characters long, and should include:'**
  String passwordMustBeCharactersLongShouldInclude(Object counter);

  /// No description provided for @youWereAllSet.
  ///
  /// In en, this message translates to:
  /// **'{userName}, you\'re all set!'**
  String youWereAllSet(Object userName);

  /// No description provided for @setChildPreferences.
  ///
  /// In en, this message translates to:
  /// **'Set {childName}\'s preferences'**
  String setChildPreferences(Object childName);

  /// No description provided for @weHaveSetEverythingForChild.
  ///
  /// In en, this message translates to:
  /// **'We\'ve set everything for {childName}'**
  String weHaveSetEverythingForChild(Object childName);

  /// No description provided for @whatChildColorType.
  ///
  /// In en, this message translates to:
  /// **'What is {childName}\'s color type?'**
  String whatChildColorType(Object childName);

  /// No description provided for @whatChildFavouriteColorsPatterns.
  ///
  /// In en, this message translates to:
  /// **'What are {childName}\'s favourite colors and patterns?'**
  String whatChildFavouriteColorsPatterns(Object childName);

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
