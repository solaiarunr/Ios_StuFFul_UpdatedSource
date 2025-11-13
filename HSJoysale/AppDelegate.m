//
//  AppDelegate.m
//  HSJoysale
// Srart
//  Created by Hitasoft on 04/12/15.
//  Copyright © 2015 Hitasoft.f All rights reserved.
//

#import "AppDelegate.h"

#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <Fabric/Fabric.h>
#import <Crashlytics/Crashlytics.h>
#import "HomePage.h"
#import "MessagePage.h"
#import "welcomeScreen.h"
#import "CategoryTab.h"
#import "Braintree/BraintreeCore.h"
#import "Braintree/BTAppSwitch.h"
#import "ISMessages.h"
#import "NotificationPage.h"
#import "AHKNavigationController/AHKNavigationController.h"
#import <Social/Social.h>
#import <FirebaseMessaging/FirebaseMessaging.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "SiteMaintenancePage.h"
#import <FirebaseUI/FirebasePhoneAuthUI.h>

//NSString *BraintreeDemoAppDelegatePaymentsURLScheme = @"com.app.stufful.payments";


#define SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(v)  ([[[UIDevice currentDevice] systemVersion] compare:v options:NSNumericSearch] != NSOrderedAscending)
#define SYSTEM_VERSION_LESS_THAN(v)                 ([[[UIDevice currentDevice] systemVersion] compare:v options:NSNumericSearch] == NSOrderedAscending)


@implementation AppDelegate

@synthesize navi;
@synthesize sendAboutMessage;
@synthesize hideBarFromDetailpage;
@synthesize homePageObj,messagePageObj,CategoryTabObj;
@synthesize defensiveClassObj,buynowModuleFlag,exchangeModuleFlag,promotionModuleFlag,addbannerModuleFlag,siteMaintenanceModuleFlag;
@synthesize tabViewControllerObj,tabID;
@synthesize HomeSearchtempArray,HomeSearchArray,HomeDictForCatID,HomeDictForCatIDtemp;
@synthesize searchHistoryArray,addSenseFlag;
@synthesize advanceCategorySearchArray,advanceCategorySearchtempArray,advancesearchFlag,filterCategoryArray,CategoryDictForCatID,CategoryDictForCatIDtemp,addcategoryFilterDict,getcategoryDict,filterSubcategoryDic;
@synthesize exchangeDetaiArray,exchangeTypeIndex;
@synthesize currentlatitude,currentlongitude,currentPlacemark,selectedLocationArray,defaultlatitude,defaultlongitude;
@synthesize FilterFromFlag,favHomeFlag,CategoryTabbed,fromAddproduct,facebookflag,deleteProduct,promoteProduct;
@synthesize userDetailTempArray,UserDetailArray,editProfileArray,addProfilePhoto,userIDArray,languageSelected,followerIdArray,languageDict,BankDetailArray,languageCode;
@synthesize receiverdataArray,currentChater,distancestring;
@synthesize imageCapturedArray,selectedImageArray,addProductPhotos,editFlag,editImageFlag,removedItemArray,postProductArray;
@synthesize detailPageArray,detailArraySelectedIndex,commentCount,buynowArray;
@synthesize windowWidth,windowHeight;
@synthesize sizeMakeClass,devicetokenArray;
@synthesize multiColorLoader;
@synthesize addproductView;
@synthesize chatfilter,Passwordfilter,Emailfilter,fullnamefilter,usernamefilter,ChatImgURL;
@synthesize bigFont,titleSize,headingSize,normalText,smallText,largetText;
@synthesize notificationredirectionFlag,showNotificationFlag;
@synthesize myorderParticularArray,mysaleParticularArray,myorderIndexpath,mysaleIndexpath;
@synthesize mapLocationArray,chatImgarray,Sharelocationarray;
@synthesize bannerDetailsArray,bannerEnable,countDetailDict,PromotionSuccessFlag,langchangeFlag,latlongFlag;
@synthesize isCalledFlag;
@synthesize chat_template;
@synthesize offerPayment,offer_price,offer_id,tabPostFrom,admob,admobid;
@synthesize location_lat,location_lng,location_address,search_lat,search_lng,search_address,googlemapkey;
@synthesize media_url,upload_url,video_max_size,video_max_duration;
@synthesize isProductBeforeLoad;

static NSString * const kClientID =
@"850233457844-ao9mlcj0g5ovq0mksu48fb2nr0mjfnse.apps.googleusercontent.com";

//@"208289128788-qk1ssaao2ehc7fpk09i0ci1o0sa155he.apps.googleusercontent.com";


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    //For showing Splash Screen
    //Admin Data calling
    categoryAdded = NO;
    buynowModuleFlag = YES;
    exchangeModuleFlag = YES;
    PromotionSuccessFlag = NO;
    langchangeFlag = NO;
    latlongFlag=NO;
    isCalledFlag = NO;
    sendAboutMessage = NO;
    tabPostFrom = @"custom";
    offer_id = @"";
    isProductBeforeLoad = NO;
    //add
    _BankFlag = FALSE;
    addSenseFlag = YES;
    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] != NULL) {
        search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
        search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]floatValue];
        search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]floatValue];
    }else{
        search_address = @"WorldWide";
        search_lat = 0;
        search_lng = 0;
    }
    if (@available(iOS 15.0, *))
    {
        UITableView.appearance.sectionHeaderTopPadding = 0;
    }
    [[IQKeyboardManager sharedManager] setEnable:true];
    [self getvideodatafromAdmin];
    
    //Appdelegate fetch gms location result
//    [GMSServices provideAPIKey:@"AIzaSyANzSe1W8g8x6ByGlYsPA5AEEoNlwcgb0E"];
//    [GMSPlacesClient provideAPIKey:@"AIzaSyANzSe1W8g8x6ByGlYsPA5AEEoNlwcgb0E"];

//    if ([self connectedToNetwork] == NO)
//    {
//        [self networkError];
//    }else{
    [self performSelectorOnMainThread:@selector(adminchecking) withObject:nil waitUntilDone:YES];
//    }
    //sleep(5.0);
    [[NSUserDefaults standardUserDefaults] setValue:@(NO) forKey:@"_UIConstraintBasedLayoutLogUnsatisfiable"];
    
    //Get current location
//    if ([self connectedToNetwork] == NO)
//    {
//        [self networkError];
//    }else{
    [self performSelectorOnMainThread:@selector(getLocationnonvoid) withObject:nil waitUntilDone:YES];
//    }
//    [Fabric with:@[[Twitter class]]];
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    //Framework Access
  //  [PayPal initializeWithAppID:@"APP-80W284485P519543T" forEnvironment:ENV_NONE];
//    [Fabric with:@[[Crashlytics class]]];
    [[FBSDKApplicationDelegate sharedInstance] application:application
                             didFinishLaunchingWithOptions:launchOptions];
    [GIDSignIn sharedInstance].clientID = kClientID;
   // [BTAppSwitch setReturnURLScheme:BraintreeDemoAppDelegatePaymentsURLScheme];
    
    chatImgarray = [[NSMutableArray alloc]initWithCapacity:0];
    [chatImgarray addObject:@""]; //Chat page img array
    
    // sahre lat and long value
    chat_template = [[NSMutableArray alloc]init];
    Sharelocationarray = [[NSMutableArray alloc]initWithCapacity:0];
    [Sharelocationarray addObject:@""]; //lat
    [Sharelocationarray addObject:@""]; //long

    //TODO:Initialization
    
    tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
    navi = [[AHKNavigationController alloc]initWithRootViewController:tabViewControllerObj];
    homePageObj = [[HomePage alloc]init];
    welcomeScreenObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    messagePageObj = [[MessagePage alloc]initWithNibName:@"MessagePage" bundle:nil];
    CategoryTabObj=[[CategoryTab alloc]initWithNibName:@"CategoryTab" bundle:nil];
//    profilePageObj =[[NewProfilePage alloc]init];
    defensiveClassObj = [[DefensiveClass alloc]init];
    sizeMakeClass = [[CGSuggestionSizeMake alloc]init];
    
    promotionModuleFlag = NO;
    addbannerModuleFlag = NO;
    siteMaintenanceModuleFlag = NO;

    searchHistoryArray = [[NSMutableArray alloc]init];
    offerPayment = NO;


    hideBarFromDetailpage  = NO;
    //Array Initialization
    
    countDetailDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    selectedLocationArray = [[NSMutableArray alloc]initWithCapacity:0];
    imageCapturedArray = [[NSMutableArray alloc]initWithCapacity:0];
    selectedImageArray = [[NSMutableArray alloc]initWithCapacity:0];
    detailPageArray = [[NSMutableArray alloc]initWithCapacity:0];
    exchangeDetaiArray = [[NSMutableArray alloc]initWithCapacity:0];
    removedItemArray = [[NSMutableArray alloc]initWithCapacity:0];
    addProductPhotos = [[NSMutableArray alloc]initWithCapacity:0];
    advanceCategorySearchArray = [[NSMutableArray alloc]initWithCapacity:0];
    advanceCategorySearchtempArray = [[NSMutableArray alloc]initWithCapacity:0];
    HomeSearchArray = [[NSMutableArray alloc]initWithCapacity:0];
    HomeSearchtempArray = [[NSMutableArray alloc]initWithCapacity:0];
    UserDetailArray = [[NSMutableArray alloc]initWithCapacity:0];
    BankDetailArray = [[NSMutableArray alloc]initWithCapacity:0];
    filterCategoryArray = [[NSMutableArray alloc]initWithCapacity:0];
    receiverdataArray = [[NSMutableArray alloc]initWithCapacity:0];
    postProductArray = [[NSMutableArray alloc]initWithCapacity:0];
    editProfileArray = [[NSMutableArray alloc]initWithCapacity:0];
    followerIdArray = [[NSMutableArray alloc]initWithCapacity:0];
    userIDArray = [[NSMutableArray alloc]initWithCapacity:0];
    addProfilePhoto= [[NSMutableArray alloc]initWithCapacity:0];
    devicetokenArray = [[NSMutableArray alloc]initWithCapacity:0];
    userDetailTempArray = [[NSMutableArray alloc]initWithCapacity:0];
    myorderParticularArray = [[NSMutableArray alloc]initWithCapacity:0];
    mysaleParticularArray = [[NSMutableArray alloc]initWithCapacity:0];
    buynowArray = [[NSMutableArray alloc]initWithCapacity:0];
    mapLocationArray = [[NSMutableArray alloc]initWithCapacity:0];
    bannerDetailsArray = [[NSMutableArray alloc]initWithCapacity:0];
    //Dictionary intialization
    
    addcategoryFilterDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    getcategoryDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    filterSubcategoryDic = [[NSMutableDictionary alloc]initWithCapacity:0];
    CategoryDictForCatID = [[NSMutableDictionary alloc]initWithCapacity:0];
    CategoryDictForCatIDtemp = [[NSMutableDictionary alloc]initWithCapacity:0];
    HomeDictForCatID = [[NSMutableDictionary alloc]initWithCapacity:0];
    HomeDictForCatIDtemp = [[NSMutableDictionary alloc]initWithCapacity:0];
    languageDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    
    
    [[UINavigationBar appearance] setTranslucent:FALSE];
    [[UINavigationBar appearance] setShadowImage:[[UIImage alloc] init]];
    [[UINavigationBar appearance] setBackgroundImage:[[UIImage alloc] init] forBarMetrics:UIBarMetricsDefault];
    
    [[UINavigationBar appearance] setBarTintColor:[UIColor whiteColor]];
    dateformatter=[[NSDateFormatter alloc]init];
    
    //TODO:Functionality
    
//    windowWidth = self.window.frame.size.width;
//    windowHeight = self.window.frame.size.height;
        windowWidth = UIScreen.mainScreen.bounds.size.width;
        windowHeight = self.window.frame.size.height;
    [dateformatter setLocale:[NSLocale currentLocale]];
    [dateformatter setDateFormat:@"MMM dd, yyyy HH:mm"];
    
    [selectedLocationArray addObject:@"0.0"]; //0.latitude
    [selectedLocationArray addObject:@"0.0"]; //1.longitude
    [selectedLocationArray addObject:@"WorldWide"]; //2.placemark
    
    [HomeSearchArray addObject:@""];//0.latitude
    [HomeSearchArray addObject:@""];//1.longitude
    [HomeSearchArray addObject:@"WorldWide"];//2.Current Placemark
    [HomeSearchArray addObject:@""];//3.distance
    [HomeSearchArray addObject:@""];//4.PostWithin
    [HomeSearchArray addObject:@""];//5.sortBy
    [HomeSearchArray addObject:@""];//6.Category
    [HomeSearchArray addObject:@""];//7.SubCategory
    [HomeSearchArray addObject:@""];//8.search
    [HomeSearchArray addObject:@""];//9.price
    NSArray * emptyArray = [[NSArray alloc] init];
    [HomeSearchArray addObject:emptyArray];//10.filterparams
    [HomeSearchArray addObject:@""];//11.filterarray
    [HomeSearchArray addObject:@""];//12.filterparams ids
    [HomeSearchArray addObject:@""];//13.category name
    [HomeSearchArray addObject:@""];//14.subcategory name
    [HomeSearchArray addObject:@""];//15.product condition enable
    [HomeSearchArray addObject:@""];//16.product condition name
    [HomeSearchArray addObject:@""];//17.filter scroll array home

    [HomeSearchtempArray addObject:@""];//0.latitude
    [HomeSearchtempArray addObject:@""];//1.longitude
    [HomeSearchtempArray addObject:@""];//2.Current Placemark
    [HomeSearchtempArray addObject:@""];//3.distance
    [HomeSearchtempArray addObject:@""];//4.PostWithin
    [HomeSearchtempArray addObject:@""];//5.shortBy
    [HomeSearchtempArray addObject:@""];//6.price
    
    [advanceCategorySearchArray addObject:@""];//0.latitude
    [advanceCategorySearchArray addObject:@""];//1.longitude
    [advanceCategorySearchArray addObject:@"WorldWide"];//2.Current Placemark
    [advanceCategorySearchArray addObject:@""];//3.distance
    [advanceCategorySearchArray addObject:@""];//4.PostWithin
    [advanceCategorySearchArray addObject:@""];//5.sortBy
    [advanceCategorySearchArray addObject:@""];//6.Category
    [advanceCategorySearchArray addObject:@""];//7.SubCategory
    [advanceCategorySearchArray addObject:@""];//8.price
    
    [advanceCategorySearchtempArray addObject:@""];//0.latitude
    [advanceCategorySearchtempArray addObject:@""];//1.longitude
    [advanceCategorySearchtempArray addObject:@""];//2.Current Placemark
    [advanceCategorySearchtempArray addObject:@""];//3.distance
    [advanceCategorySearchtempArray addObject:@""];//4.PostWithin
    [advanceCategorySearchtempArray addObject:@""];//5.shortBy
    [advanceCategorySearchtempArray addObject:@""];//6.price
    
    [filterCategoryArray addObject:@""];//0.categoryID
    [filterCategoryArray addObject:@""];//1.categoryName
    [filterCategoryArray addObject:@""];//2.SubcategoryID
    [filterCategoryArray addObject:@""];//3.SubcategoryName
    
    [receiverdataArray addObject:@""];//0.UserID
    [receiverdataArray addObject:@""];//1.UserName
    [receiverdataArray addObject:@""];//2.Userimage
    [receiverdataArray addObject:@""];//3.call From (@"item",@"message")
    [receiverdataArray addObject:@""];//4.itemid
    [receiverdataArray addObject:@""];//5.itemimage
    [receiverdataArray addObject:@""];//6.item title
    [receiverdataArray addObject:@""];//7.fullname for show navigationbar name
    
    [postProductArray addObject:@""];//0.categoryID
    [postProductArray addObject:@""];//1.subcategoryID
    [postProductArray addObject:@""];//2.Title
    [postProductArray addObject:@""];//3.Description
    [postProductArray addObject:@""];//4.Price
    [postProductArray addObject:@"USD"];//5.CurrencyCode
    [postProductArray addObject:@""];//6.ProductCondition
    [postProductArray addObject:@""];//7.Location
    [postProductArray addObject:@""];//8.Exchange to Buy
    [postProductArray addObject:@""];//9.Fixeggd Price
    [postProductArray addObject:@""];//10.Latitude
    [postProductArray addObject:@""];//11.longitude
    [postProductArray addObject:@""];//12.Instant_buy
    [postProductArray addObject:@""];//13.paypalID
    [postProductArray addObject:@""];//14.shippingCost
    [postProductArray addObject:@""];//15.countryID
    [postProductArray addObject:@""];//16.filterparams
    [postProductArray addObject:@""];//17.filter
    [postProductArray addObject:@""];//18.youtube link
    [postProductArray addObject:@""];//19.sub category name 

    [editProfileArray addObject:@""];//0.UserID
    [editProfileArray addObject:@""];//1.Fullname
    [editProfileArray addObject:@""];//2.UserImg
    [editProfileArray addObject:@""];//3.Facebook
    [editProfileArray addObject:@""];//4.Mobilenumber
    [editProfileArray addObject:@""];//5.Show mobilenumber
    
    [addProfilePhoto addObject:@""]; //for profile Photo
    
    [myorderParticularArray addObject:@""]; //for replace myorder datas
    [mysaleParticularArray addObject:@""]; //for replace mysale datas
    myorderIndexpath = @"";
    mysaleIndexpath = @"";

    deleteProduct = @"";
    promoteProduct=@"";
    languageSelected=checkAndSetLanguage(); //Default Language
    fromAddproduct=@"NO";
    chatfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ ()*-+=.,@&amp;?#!$%:_&lt;&gt;&quot;^ ";
    Passwordfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ.$@#%-*:?!_,&amp;";
    Emailfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ.@-_";
    fullnamefilter=@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ ";
    usernamefilter=@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
    CategoryTabbed=@"Category";
    detailArraySelectedIndex = 0;
    ChatImgURL=@"";
    
    
    //Allow notification
    showNotificationFlag = YES;
    currentChater = @"";
    distancestring = @"";
    //Font Customize size
    if (isAboveiOSVersion7) {
        bigFont=28;
        
        titleSize=20;
        headingSize=18;
        normalText=16;
        smallText=14;
        largetText=12;
    }
    else
    {
        bigFont=26;
        titleSize=18;
        headingSize=16;
        normalText=14;
        smallText=12;
        largetText=10;
    }
    
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:@"appfirsttime"]){
        [UIApplication sharedApplication].statusBarHidden = YES;

    }else{
        [UIApplication sharedApplication].statusBarHidden = NO;

    }
    
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"location"]!=NULL)
    {
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//set lat
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//set lon
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//set placemark
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:3]];//current lat
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:4]];//current lon
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:5]];//current placemark
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6]];//current Mode
        
        //Homepage
        }
    else{
        [mapLocationArray addObject:@""];//set lat
        [mapLocationArray addObject:@""];//set lon
        [mapLocationArray addObject:@""];//set placemark
        [mapLocationArray addObject:@""];//current lat
        [mapLocationArray addObject:@""];//current lon
        [mapLocationArray addObject:@""];//current placemark
        [mapLocationArray addObject:@"WorldWide"];//current Mode
        [[NSUserDefaults standardUserDefaults]  setValue:mapLocationArray forKey:@"location"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
    {
    [HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//latitude 0
    [HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//longitude 1
    [HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//Current Placemark 2
    }
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]!=NULL)
    {
        [postProductArray replaceObjectAtIndex:10 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:0]];//latitude 0
        [postProductArray replaceObjectAtIndex:11 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:1]];//longitude 1
        [postProductArray replaceObjectAtIndex:7 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:2]];//Current Placemark 2
    }
    else{

        [postProductArray replaceObjectAtIndex:7 withObject:@""];

    }
    
    
    //Language Parsing
    //Check for first time set language english
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"language"]==NULL)
    {
        [[NSUserDefaults standardUserDefaults]  setValue:checkAndSetLanguage() forKey:@"language"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }else{
        languageSelected = [[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    }
    NSLog(@"languageSelected:%@",languageSelected);
    
    //TODO:fuctionCall
    [self performSelectorOnMainThread:@selector(changingLanguage) withObject:nil waitUntilDone:YES];
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else{
        [self performSelectorOnMainThread:@selector(getProfileInfo) withObject:nil waitUntilDone:YES];
        [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:YES];
    }
//    [self adminchecking];
    
    
    

    
    //TODO:appearance
    
    [navi setNavigationBarHidden:YES];
    self.window.rootViewController = navi;
    self.window.backgroundColor = [UIColor whiteColor];
    
    //TODO:add Product
    
    addproductView = [[UIView alloc]init];
    [addproductView setFrame:CGRectMake(0-200,windowHeight-120,200, 50)];
    [addproductView setBackgroundColor:[UIColor clearColor]];
    [navi.view addSubview:addproductView];
    
    UIButton * takePhotoBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    UIButton * fromGalleryBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [takePhotoBtn setFrame:CGRectMake(10,5,40,40)];
    [fromGalleryBtn setFrame:CGRectMake(150,5,40,40)];
    
    [takePhotoBtn setBackgroundColor:AppThemeColor];
    [fromGalleryBtn setBackgroundColor:AppThemeColor];
    
    [addproductView addSubview:takePhotoBtn];
    [addproductView addSubview:fromGalleryBtn];
    [self prefersStatusBarHidden];
    [UIApplication sharedApplication].statusBarHidden = NO;

    [self.window makeKeyAndVisible];
    
    [FIRApp configure];
    //[self registerForRemoteNotifications];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(tokenRefreshNotification:) name:kFIRInstanceIDTokenRefreshNotification object:nil];
    [FIRMessaging messaging].delegate = self;
  
    [UNUserNotificationCenter currentNotificationCenter].delegate = self;
    UNAuthorizationOptions authOptions =
    UNAuthorizationOptionAlert
    | UNAuthorizationOptionSound
    | UNAuthorizationOptionBadge;
    [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:authOptions completionHandler:^(BOOL granted, NSError * _Nullable error) {
    }];
    
    // For iOS 10 data message (sent via FCM)
    [[UIApplication sharedApplication] registerForRemoteNotifications];
    
    return YES;
}
NSString *checkAndSetLanguage() {
    NSDictionary *supportedLanguages = @{
        @"fr": @"Français",
        @"de": @"Deutsch",
        @"lv": @"Latviešu",
        @"pl": @"Polski",
        @"en": @"English"
    };
    NSString *defaultLanguage = @"en";

    // Get the current language code
    NSString *currentLanguage = [[[NSLocale preferredLanguages] firstObject] substringToIndex:2];

    // Check if the current language is supported
    if ([supportedLanguages objectForKey:currentLanguage]) {
        return supportedLanguages[currentLanguage];
    } else {
        // If not supported, return English as the default language
        return supportedLanguages[defaultLanguage];
    }
}

- (void)tokenRefreshNotification:(NSNotification *)notification
{
    NSString *refreshedToken = [[FIRInstanceID instanceID] token];
    NSLog(@"fir token is %@",refreshedToken);
    
    if (refreshedToken!=nil)
    {
        
        [[NSUserDefaults standardUserDefaults]setObject:refreshedToken forKey:@"DToken"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"user_id"]!=NULL)
        {
            //[self registerDeviceTokenToServer];
        }
    }
    //[self connectToFcm];
}

- (void)connectToFcm
{
    if (![[FIRInstanceID instanceID] token]) {
        return;
    }
    [[FIRMessaging messaging] disconnect];
    [[FIRMessaging messaging] connectWithCompletion:^(NSError * _Nullable error) {
        if (error != nil) {
            NSLog(@"Unable to connect to FCM. %@", error);
        } else {
            NSLog(@"Connected to FCM.");
            //test
        }
    }];
}

- (BOOL)prefersStatusBarHidden
{
    return NO;
}


#pragma mark - App Agreement

-(void) addingWebSubView
{
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:@"appfirsttime"])
    {
        {

            
            htmlview = [[UIView alloc]init];
            [htmlview setBackgroundColor:BackGroundColor];
            [htmlview setFrame:CGRectMake(0, 0,windowWidth,windowHeight)];
            [self.window addSubview:htmlview];
            [self.window bringSubviewToFront:htmlview];
            
            UIImageView * appBarImage = [[UIImageView alloc]init];
            [appBarImage setImage:[UIImage imageNamed:@"applicatiobbarlogo.png"]];
            if (is_iPhoneX) {
                [appBarImage setFrame:CGRectMake(0,30,windowWidth,44)];
            }else{
                [appBarImage setFrame:CGRectMake(0,20,windowWidth,44)];
            }
            [htmlview addSubview:appBarImage];
            
            UIImageView * bgImgView = [[UIImageView alloc]init];
            [bgImgView setImage:[UIImage imageNamed:@"bg.png"]];
            [bgImgView setFrame:CGRectMake(0,20,windowWidth,windowHeight-20)];
            [htmlview addSubview:bgImgView];
            
            UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
            [headerLabel setText:AppName];
            [headerLabel setFont:[UIFont fontWithName:appFontBold size:20]];
            [headerLabel setTextColor:AppThemeColor];
            [headerLabel setBackgroundColor:[UIColor clearColor]];
            [headerLabel setTextAlignment:NSTextAlignmentCenter];
            if (is_iPhoneX) {
                [headerLabel setFrame:CGRectMake(0,30,windowWidth,44)];
            }else{
                [headerLabel setFrame:CGRectMake(0,20,windowWidth,44)];
            }
            [htmlview addSubview:headerLabel];
         
            
            TOSwebview = [[WKWebView alloc]init];
//            TOSwebview.delegate = self;
            if (is_iPhoneX) {
                [TOSwebview setFrame:CGRectMake(10,74,windowWidth-20,windowHeight-150)];
            }else{
                [TOSwebview setFrame:CGRectMake(10,74,windowWidth-20,windowHeight-140)];
            }
            [htmlview addSubview:TOSwebview];
            
            multiColorLoader=[[BLMultiColorLoader alloc]init];
            multiColorLoader.lineWidth = 2.0;
            multiColorLoader.colorArray = [NSArray arrayWithObjects:[UIColor redColor],
                                           [UIColor purpleColor],
                                           [UIColor greenColor],
                                           [UIColor blueColor], nil];
            [multiColorLoader setFrame:CGRectMake((windowWidth-30)/2, (windowHeight-30)/2, 30, 30)];
            [multiColorLoader startAnimation];
            [TOSwebview addSubview:multiColorLoader];
            
            UIView * bgview = [UIView new];
            [bgview setBackgroundColor:[UIColor whiteColor]];
            [htmlview addSubview:bgview];
            
            
            UIButton * acceptBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [acceptBtn addTarget:self action:@selector(goToHomePage) forControlEvents:UIControlEventTouchUpInside];
            [acceptBtn setBackgroundColor:AppThemeColor];
            [acceptBtn setTitle:[self.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
            [acceptBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
            [acceptBtn.layer setBorderWidth:1];
            [acceptBtn.layer setBorderColor:AppThemeColor.CGColor];
            [acceptBtn setTintColor:whitecolor];
            [acceptBtn.layer setCornerRadius:3];
            [acceptBtn.layer setMasksToBounds:YES];
            [htmlview addSubview:acceptBtn];
            
            UIButton * denyBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [denyBtn setFrame:CGRectMake((windowWidth/2)+((windowWidth/2)-144)/2,windowHeight-50, 144, 42)];
            [denyBtn setBackgroundColor:whitecolor];
            [denyBtn.layer setBorderWidth:1];
            [denyBtn.layer setBorderColor:AppThemeColor.CGColor];
            [denyBtn setTintColor:AppThemeColor];
            [denyBtn setTitle:[languageDict objectForKey:@"deny"] forState:UIControlStateNormal];
            [denyBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [denyBtn setTitleColor:AppThemeColor forState:UIControlStateSelected];
            
            [denyBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
            [denyBtn.layer setCornerRadius:3];
            [denyBtn.layer setMasksToBounds:YES];
            
            if (is_iPhoneX) {
                [denyBtn setFrame:CGRectMake(7.5,windowHeight-65,(windowWidth/2)-10,45)];
                [acceptBtn setFrame:CGRectMake((windowWidth/2)+2.5, windowHeight-65, (windowWidth/2)-10,45)];
            }else{
                [denyBtn setFrame:CGRectMake(5,windowHeight-45,(windowWidth/2)-10,35)];
                [acceptBtn setFrame:CGRectMake((windowWidth/2)+5, windowHeight-45, (windowWidth/2)-10,35)];
            }
            [denyBtn addTarget:self action:@selector(denyBtnTapped) forControlEvents:UIControlEventTouchUpInside];
            [htmlview addSubview:denyBtn];
            if (is_iPhoneX) {
                [bgview setFrame:CGRectMake(0, windowHeight-70,windowWidth,55)];
            }else{
                [bgview setFrame:CGRectMake(0, windowHeight-55,windowWidth,55)];
            }
            [bgview setBackgroundColor:[UIColor whiteColor]];
            
            
            [bgImgView release];
            [appBarImage release];
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@tos",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                NSError *parseError = nil;
                if(data!=nil){
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
               
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [multiColorLoader stopAnimation];
                        NSString * htmlStr = [NSString stringWithFormat:@"<meta name=\"viewport\" content=\"initial-scale=1.0\" /> <div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                                              appFontRegular,self.windowWidth-30,
                                              16,
                                              [responseDictionary objectForKey:@"message"]];
                        
                        [TOSwebview loadHTMLString:htmlStr baseURL:nil];
                        [TOSwebview.scrollView setBounces:NO];
                        [TOSwebview.scrollView setBouncesZoom:NO];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                }else{
                    
                }
            }];
            [dataTask resume];
        }
    }
}

#pragma mark  FirstTime Load for webview

-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    [multiColorLoader setHidden:YES];

}
-(void) goToHomePage
{
//    UIView *statusBar = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
//
//    if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
//        statusBar.backgroundColor = AppThemeColor;
//    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
        tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
        navi = [[AHKNavigationController alloc]initWithRootViewController:tabViewControllerObj];
        [navi setNavigationBarHidden:YES];
        self.window.rootViewController = navi;
        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
        [defaults setBool:YES forKey:@"appfirsttime"];
        
        [htmlview removeFromSuperview];
    });
}

-(void) denyBtnTapped
{
    exit(0);
}

#pragma mark - tabbar
-(void) tabbarFrameHide{
    [tabViewControllerObj.tabBarController hideNewTabBar];
    [tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, windowWidth, windowHeight+50)];
}


#pragma mark - LocationManager
-(void) getLocationnonvoid
{
    //Check location Service Enabled
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{ //dispatch for UI Response warning
        NSLog(@"Location services enabled: %@", [CLLocationManager locationServicesEnabled] ? @"YES" : @"NO");
//    if ([CLLocationManager locationServicesEnabled])
//    {
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        // If the status is denied or only granted for when in use, display an alert
        if (status == kCLAuthorizationStatusAuthorizedWhenInUse){

        locationManager=[[CLLocationManager alloc] init];
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        if(status!=2){
            [locationManager setDelegate:self];
            locationManager.distanceFilter = 100.0; //whenever we move
            locationManager.desiredAccuracy = kCLLocationAccuracyBest;
            [locationManager startUpdatingLocation];
            [locationManager startUpdatingHeading];
            
            geocoder = [[CLGeocoder alloc] init];
            CLLocation *location = [locationManager location];
            CLLocationCoordinate2D coordinate = [location coordinate];
            currentlongitude=coordinate.longitude;
            currentlatitude=coordinate.latitude;
            defaultlongitude=coordinate.longitude;
            defaultlatitude=coordinate.latitude;

            [self getPlacemark];
//            [self getAddressFromGMS:coordinate];
        }else{
            currentlongitude=0;
            currentlatitude=0;
            defaultlongitude=0;
            defaultlatitude=0;
            currentPlacemark=@"WorldWide";
        }
    }else{
        currentlongitude=0;
        currentlatitude=0;
        currentPlacemark=@"WorldWide";
        defaultlongitude=0;
        defaultlatitude=0;
        [self getLocationnonvoid];
    }
    });
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
    {
        //Location already set
    }
    else
    {
        NSMutableArray * chooseArray = [[NSMutableArray alloc]init];
        [chooseArray addObject:@""];//latitude
        [chooseArray addObject:@""];//longitude
        [chooseArray addObject:@"WorldWide"];//Current Placemark
        [[NSUserDefaults standardUserDefaults]setObject:chooseArray forKey:@"choosedDataArray"];
    }
}

-(void) getPlacemark
{
    CLGeocoder *ceo = [[CLGeocoder alloc]init];
    CLLocation *loc = [[CLLocation alloc]initWithLatitude:currentlatitude longitude:currentlongitude];
    currentPlacemark=@"WorldWide";
    [ceo reverseGeocodeLocation:loc
              completionHandler:^(NSArray *placemarks, NSError *error) {
        CLPlacemark *placemark = [placemarks objectAtIndex:0];
        //String to hold address
        NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@","];
        NSLog(@"I am currently at %@",locatedAt);
        currentPlacemark=[NSString stringWithFormat:@"%@",locatedAt];
        
        [mapLocationArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%f",currentlatitude]];
        [mapLocationArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%f",currentlongitude]];
        [mapLocationArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@",currentPlacemark]];
        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
        if ([currentPlacemark isEqualToString:@"North Atlantic Ocean"]) {
            [defaults setObject:@"WorldWide" forKey:@"initial_address"];
            [defaults setObject:@"0" forKey:@"initial_lat"];
            [defaults setObject:@"0" forKey:@"initial_lng"];
        }else if ([currentPlacemark isEqual:nil]){
            [defaults setObject:@"WorldWide" forKey:@"initial_address"];
            [defaults setObject:@"0" forKey:@"initial_lat"];
            [defaults setObject:@"0" forKey:@"initial_lng"];
        }else if ([currentPlacemark containsString:@"nil"]) {
            [defaults setObject:@"WorldWide" forKey:@"initial_address"];
            [defaults setObject:@"0" forKey:@"initial_lat"];
            [defaults setObject:@"0" forKey:@"initial_lng"];
        }else{
            [defaults setObject:[NSString stringWithFormat:@"%@",currentPlacemark] forKey:@"initial_address"];
            [defaults setObject:[NSString stringWithFormat:@"%f",currentlatitude] forKey:@"initial_lat"];
            [defaults setObject:[NSString stringWithFormat:@"%f",currentlongitude] forKey:@"initial_lng"];
            
            [selectedLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",currentPlacemark]];
            [selectedLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",currentlatitude]];
            [selectedLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",currentlongitude]];
            
            if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
            }
            else{
                if (![[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:((void)(@"%@"),currentPlacemark)]){
                    
                }else{
                    [defaults setObject:[NSString stringWithFormat:@"%@",currentPlacemark] forKey:@"search_temp_address"];
                    [defaults setObject:[NSString stringWithFormat:@"%f",currentlatitude] forKey:@"search_temp_lat"];
                    [defaults setObject:[NSString stringWithFormat:@"%f",currentlongitude] forKey:@"search_temp_lng"];
                }
            }
        }
        
        
        [[NSUserDefaults standardUserDefaults]setObject:@"true" forKey:@"profile_updated"];
        [[NSUserDefaults standardUserDefaults]setObject:placemark.locality forKey:@"profile_city"];
        [[NSUserDefaults standardUserDefaults]setObject:placemark.administrativeArea forKey:@"profile_state"];
        [[NSUserDefaults standardUserDefaults]setObject:placemark.country forKey:@"profile_country"];
        [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",placemark.locality,placemark.administrativeArea,placemark.country] forKey:@"profile_location"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        
    }
    ];
}

//get Google API current location for post product --> GMS Location mismatch current location
//- (void)getAddressFromGMS: (CLLocationCoordinate2D)coordinate{
//    dispatch_async(dispatch_get_main_queue(), ^{
//        [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
//            NSLog(@"reverse geocoding results:");
//            if ([[response results] count] != 0) {
//                GMSAddress * addressObj = [[response results] firstObject];
//                NSLog(@"coordinate.latitude=%f", addressObj.coordinate.latitude);
//                NSLog(@"coordinate.longitude=%f", addressObj.coordinate.longitude);
//                NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
//                NSLog(@"locality=%@", addressObj.locality);
//                NSLog(@"subLocality=%@", addressObj.subLocality);
//                NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
//                NSLog(@"postalCode=%@", addressObj.postalCode);
//                NSLog(@"country=%@", addressObj.country);
//                if (addressObj.lines.count != 0){
//                    NSLog(@"lines=%@", addressObj.lines);
//                    [selectedLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",addressObj.lines.firstObject]];
//                }
//            }
//        }];
//    });
//}

- (void)requestWhenInUseAuthorization
{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [self.languageDict valueForKey:@"alert"];
        NSString *message = [self.languageDict valueForKey:@"location_permission"];
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:title
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];

                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[self.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];

        [self.window.rootViewController presentViewController:alert animated:true completion:nil];

        
    }
    // The user has not enabled any location services. Request background authorization.
    else if (status == kCLAuthorizationStatusNotDetermined) {
        [locationManager requestWhenInUseAuthorization];
    }
}


- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations
{
    if (locations == nil)
        return;
    CLLocation *location = [manager location];
    CLLocationCoordinate2D coordinate = [location coordinate];
    currentlongitude=coordinate.longitude;
    currentlatitude=coordinate.latitude;
  
    
    [self getPlacemark];
    [[NSUserDefaults standardUserDefaults]  setValue:mapLocationArray forKey:@"location"];
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status{
    switch (status) {
        case kCLAuthorizationStatusAuthorizedWhenInUse:

        case kCLAuthorizationStatusAuthorizedAlways:

        case kCLAuthorizationStatusNotDetermined:

        case kCLAuthorizationStatusRestricted:

        case kCLAuthorizationStatusDenied:
        {

        }
            break;
        default:{

        }
            break;
    }
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error
{
}







#pragma mark - network connection
/**
 To check the network connection in the app
 */

- (BOOL) connectedToNetwork
{
    // Create zero addy
    struct sockaddr_in zeroAddress;
    bzero(&zeroAddress, sizeof(zeroAddress));
    zeroAddress.sin_len = sizeof(zeroAddress);
    zeroAddress.sin_family = AF_INET;
    
    // Recover reachability flags
    SCNetworkReachabilityRef defaultRouteReachability = SCNetworkReachabilityCreateWithAddress(NULL, (struct sockaddr *)&zeroAddress);
    SCNetworkReachabilityFlags flags;
    
    BOOL didRetrieveFlags = SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags);
    CFRelease(defaultRouteReachability);
    
    if (!didRetrieveFlags)
    {
        printf("Error. Could not recover network reachability flags\n");
        return 0;
    }
    BOOL isReachable = flags & kSCNetworkFlagsReachable;
    BOOL needsConnection = flags & kSCNetworkFlagsConnectionRequired;
    return (isReachable && !needsConnection) ? YES : NO;
}

-(void) networkError{
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[languageDict objectForKey:@"alert"]
                                 message:[languageDict objectForKey:@"Could not connect to Joysale.Please check your network connection and try again."]
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    exit(0);
                                }];

    [alert addAction:yesButton];
    [self.window.rootViewController presentViewController:alert animated:true completion:nil];

    
}
-(void) adminchecking
{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if (data!=nil)
            {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chat_template removeAllObjects];
                    [chat_template addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"chat_template"]];
                    
                    googlemapkey = @"AIzaSyANzSe1W8g8x6ByGlYsPA5AEEoNlwcgb0E";
                        NSLog(@"result Admin:%@", [responseDictionary objectForKey:@"result"]);
                    
//                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"buynow"] isEqualToString:@"disable"]){
//
//                            buynowModuleFlag = YES;
//                        }else{
//                            buynowModuleFlag = YES;
//                        }
                    
                    //addbanner
                    
                    admobid =  [[responseDictionary objectForKey:@"result"] objectForKey:@"mobile_ad_sense_ios"];

                    admob = [[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"];

                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"] isEqualToString:@"disable"]){
                            exchangeModuleFlag = NO;
                        }else{
                            exchangeModuleFlag = YES;
                        }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsense_status"] isEqualToString:@"enable"]){
                        addSenseFlag = YES;
                    }else{
                        addSenseFlag = NO;
                    }

                    
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"] isEqualToString:@"disable"]){
                            bannerEnable = NO;
                        }else{
                            bannerEnable = YES;
                            @try {
                                [bannerDetailsArray removeAllObjects];
                                [bannerDetailsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"bannerData"]];
                            } @catch (NSException *exception) {
                                
                            } @finally {
                                
                            }
                            
                        }
                    
                    
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"paid_banner"] isEqualToString:@"disable"]){
                            addbannerModuleFlag = NO;
                        }else{
                            addbannerModuleFlag = YES;
                        }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"site_maintenance"] isEqualToString:@"disable"]){
                        siteMaintenanceModuleFlag = NO;
                    }else{
                        siteMaintenanceModuleFlag = YES;
                        
                        SiteMaintenancePage* firstpageObj=[[SiteMaintenancePage alloc]initWithNibName:@"SiteMaintenancePage" bundle:nil];
                        [firstpageObj setModalPresentationStyle:UIModalPresentationFullScreen];
                        [_window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
                    }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"] isEqualToString:@"disable"]){
                        promotionModuleFlag = NO;
                    }else{
                        promotionModuleFlag = YES;
                    }

                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            }
            else
            {
                [self adminchecking];
            }
        }];
        [dataTask resume];
}
-(void) getvideodatafromAdmin
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@hts_appdefaults",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    
    NSLog(@"URL-->%@",url);
    NSLog(@"params-->%@",userUpdate);
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData* data, NSURLResponse* response, NSError* error) {
        NSError *parseError = nil;
        if (data!=nil)
        {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"check Admin Data--> %@",responseDictionary);
            
            
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                media_url = ([responseDictionary objectForKey:@"media_url"]);
                upload_url = ([responseDictionary objectForKey:@"upload_url"]);
                
                //In-Seconds
                video_max_duration = ([responseDictionary objectForKey:@"video_max_duration"]);
                //In-Minutes
                video_max_size = ([responseDictionary objectForKey:@"video_max_size"]);
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
        else
        {
            [self getvideodatafromAdmin];
        }
        
    }];
    [dataTask resume];
}
#pragma mark - Notification
-(void) addMessageFromRemoteNotification:(NSDictionary*)userInfo
{
    NSString *alretStr = [NSString stringWithFormat:@"%@",[[userInfo objectForKey:@"aps"] objectForKey:@"alert"]];
    NSRange r;
    while ((r = [alretStr rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
        alretStr = [alretStr stringByReplacingCharactersInRange:r withString:@""];

    // Create the attributed string from the alert string
    NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                  initWithData:[alretStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                  options:@{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                  documentAttributes:nil
                                                  error:nil];
    
    // Extract the plain string
    NSString *alertStr = tittleattributedString.string;
    
    // Release the attributed string to prevent memory leak
    [tittleattributedString release];
    
    // Create the alert
    ISMessages* alert = [ISMessages cardAlertWithTitle:AppName
                                               message:alertStr
                                             iconImage:[UIImage imageNamed:@"defaultuser"]
                                              duration:3.f
                                           hideOnSwipe:YES
                                             hideOnTap:YES
                                             alertType:ISAlertTypeCustom
                                         alertPosition:0];
    
    alert.titleLabelFont = SmallButtonFont;
    alert.titleLabelTextColor = whitecolor;

    alert.messageLabelFont = SmallButtonFont;
    alert.messageLabelTextColor = whitecolor;

    alert.alertViewBackgroundColor = LightBlackBGcolor;

    [alert show:^{
        // Custom action code can go here if needed
    } didHide:nil];
}

#pragma mark - Data Parsing
-(void) defaultDataParsing
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@productbeforeadd",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    NSLog(@"urlString: %@", urlString);
    NSLog(@"userUpdate: %@", userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
    
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if (data!=nil)
            {
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [addcategoryFilterDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        isProductBeforeLoad = YES;
                        NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                        NSMutableArray * countrybankArray = [[NSMutableArray alloc]initWithCapacity:0];
                        [countryListArray addObjectsFromArray:[addcategoryFilterDict objectForKey:@"country"]];
                        [countrybankArray addObjectsFromArray:[addcategoryFilterDict objectForKey:@"countrybank"]];
                        
                        for (int i=0;i<[[addcategoryFilterDict objectForKey:@"country"]count]; i++)
                        {
                            if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                            {
                                [countryListArray removeObjectAtIndex:i];
                                [addcategoryFilterDict setObject:countryListArray forKey:@"country"];
                                break;
                            }
                        }
                        for (int i=0;i<[[addcategoryFilterDict objectForKey:@"countrybank"]count]; i++)
                        {
                            if ([[[[countrybankArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                            {
                                [countrybankArray removeObjectAtIndex:i];
                                [addcategoryFilterDict setObject:countryListArray forKey:@"country"];
                                break;
                            }
                        }
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }else{
                [self defaultDataParsing];
            }
            
        }];
        [dataTask resume];
    
    [self performSelectorOnMainThread:@selector(defaultCategoryParsing) withObject:nil waitUntilDone:YES];
}
-(void) defaultCategoryParsing
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getcategory",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    NSLog(@"BASE URL %@",url);
    NSLog(@"PARAMETERS %@",userUpdate);
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSError *parseError = nil;
        if (data!=nil)
        { NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        NSLog(@"PRINT category %@",responseDictionary);
       
        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [getcategoryDict removeAllObjects];
                [getcategoryDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                categoryAdded = YES;
            });
        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
            [HSUtility adminDisable];
            categoryAdded = YES;
        }
        
        if (!categoryAdded) {
            [self performSelectorOnMainThread:@selector(defaultCategoryParsing) withObject:nil waitUntilDone:YES];
        }
        }else{
            [self defaultCategoryParsing];
        }
    }];
    [dataTask resume];
}

-(void) resetBadgeId
{
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@resetbadge",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate;
        if ([devicetokenArray count]!=0)
        {
            userUpdate =[NSString stringWithFormat:@"%@&deviceToken=%@",restAuth,[devicetokenArray objectAtIndex:0]];
        }else
        {
            userUpdate =[NSString stringWithFormat:@"%@&deviceToken=aaa",restAuth];

        }
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if(data!=nil)
            {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            }
        }];
        [dataTask resume];
    
}


-(void) getProfileInfo
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"user_id"]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                NSError *parseError = nil;
                if (data!=nil)
                {
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [UserDetailArray removeAllObjects];
                        [UserDetailArray addObjectsFromArray:[defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                        [[NSUserDefaults standardUserDefaults]setObject:[[UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                    });
                    
                }}
                else{
                    [self getProfileInfo];
                }
            }];
            [dataTask resume];
        }
}


#pragma mark - Upgrade Language

-(void) changingLanguage
{
    NSString * languageStr = @"language";
    if ([[[NSUserDefaults standardUserDefaults] objectForKey:@"language"]isEqualToString:@"Latviešu"])
    {
        languageStr = @"Latviešu";
    }
    else
    {
        languageStr = [[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    }
    languageSelected=[[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    [languageDict removeAllObjects];
    NSError *error;
    NSData *languagedata=[NSData dataWithContentsOfFile:[[NSBundle mainBundle]pathForResource:languageStr ofType:@"json"]];
    @try {
        [languageDict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:languagedata options:kNilOptions error:&error]];

    } @catch (NSException *exception) {
        
    } @finally {
        
    }
}

#pragma mark - Validation
/**
 It is used to validate Numeric String
 */
-(BOOL)isNumeric:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}

/**
 It is used to validate AlphaNumeric String
 */

-(BOOL)isAlphaNumeric:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}
/**
 It is used to validate Alphabet String
 */

-(BOOL)isAlpha:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ "] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}

/**
 This function is used to get Date from the unix time stamp
 */

-(NSString *)dateDiff:(NSString *)origDate {
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    [df setFormatterBehavior:NSDateFormatterBehavior10_4];
    [df setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    NSDate *convertedDate = [df dateFromString:origDate];
    [df release];
    NSDate *todayDate = [NSDate date];
    double ti = [convertedDate timeIntervalSinceDate:todayDate];
    ti = ti * -1;
    if(ti < 1) {
        return @"Just now";
    } else 	if (ti < 60) {
        return @"Just now";
    } else if (ti < 3600) {
        int diff = round(ti / 60);
        return [NSString stringWithFormat:@"%d minutes ago", diff];
    } else if (ti < 86400) {
        int diff = round(ti / 60 / 60);
        return[NSString stringWithFormat:@"%d hours ago", diff];
    } else if (ti < 604800) {
        int diff = round(ti / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d days ago", diff];
    }
    else if (ti < 2629743)
    {
        int diff = round(ti / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d days ago", diff];
    }
    else if (ti < 31556916) {
        int diff = round(ti / 30 / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d month ago", diff];
    }
    else
    {
        int diff = round(ti / 12 / 30 / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d Year ago", diff];
    }
}

/**
 Its used to validate email address
 */
-(BOOL) validateEmail: (NSString *) email
{
    NSString *emailRegex = @"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    BOOL isValid = [emailTest evaluateWithObject:email];
    return isValid;
}
-(NSString*)gettingLanguageCode
{
    languageCode = @"en";
    if([languageSelected isEqualToString:@"English"]){
        languageCode = @"en";
    }else if([languageSelected isEqualToString:@"Français"]){
        languageCode = @"fr";
    }else if([languageSelected isEqualToString:@"Deutsch"]){
        languageCode = @"de";
    }
//    else if([languageSelected isEqualToString:@"Русский"]){
//        languageCode = @"ru";
//        }
    else if([languageSelected isEqualToString:@"Latviešu"]){
        languageCode = @"lv";
    }
    else if([languageSelected isEqualToString:@"Polski"]){
        languageCode = @"pl";
    }
    else{
        languageCode = @"en";
    }

    
    return languageCode;
    
}


/**
 Its used to encode and decode the string
 */

-(NSString*) decodeString:(NSString*) encodedStr
{
    return encodedStr;
}

-(NSString*)attributestringtostring:(NSString*) attributeString

{
    
    NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                  initWithData: [attributeString dataUsingEncoding:NSUnicodeStringEncoding]
                                                  options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                  documentAttributes: nil
                                                  error: nil
                                                  ];
    
    return tittleattributedString.string;
    
}



#pragma mark - FB and Google login

/**
 Its is used for facebook and google plus login
 */

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 90000
- (BOOL)application:(__unused UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<NSString *,id> *)options {
    
    if ([[FIRAuth auth] canHandleURL:url]) {
        return YES;
    }

    
//    if ([[url.scheme lowercaseString] isEqualToString:[BraintreeDemoAppDelegatePaymentsURLScheme lowercaseString]]) {
//        return [BTAppSwitch handleOpenURL:url options:options];
//    }
  
    else if (!facebookflag) {
        return [[GIDSignIn sharedInstance] handleURL:url
                                   sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey]
                                          annotation:options[UIApplicationOpenURLOptionsAnnotationKey]];
        
    }
    else
    {
        BOOL handled = [[FBSDKApplicationDelegate sharedInstance] application:app
                                                                      openURL:url
                                                            sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey]
                                                                   annotation:options[UIApplicationOpenURLOptionsAnnotationKey]];
        return handled;
    }

    return YES;
}
#endif


/*
- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation
{
    if ([[url.scheme lowercaseString] isEqualToString:[BraintreeDemoAppDelegatePaymentsURLScheme lowercaseString]]) {
        return [BTAppSwitch handleOpenURL:url sourceApplication:sourceApplication];
    }
    else if (!facebookflag) {
        return [[GIDSignIn sharedInstance] handleURL:url
                                   sourceApplication:sourceApplication
                                          annotation:annotation];
    }
    else
    {
        BOOL handled = [[FBSDKApplicationDelegate sharedInstance] application:application
                                                                      openURL:url
                                                            sourceApplication:sourceApplication
                                                                   annotation:annotation];
        return handled;
    }
}
*/
/*
#ifdef __IPHONE_8_0
- (void)application:(UIApplication *)application   didRegisterUserNotificationSettings:   (UIUserNotificationSettings *)notificationSettings
{
    //register to receive notifications
    [application registerForRemoteNotifications];
}

- (void)application:(UIApplication *)application handleActionWithIdentifier:(NSString   *)identifier forRemoteNotification:(NSDictionary *)userInfo completionHandler:(void(^)())completionHandler
{
    //handle the actions
    if ([identifier isEqualToString:@"declineAction"]){
        NSLog(@"Decline");
    }
    else if ([identifier isEqualToString:@"answerAction"]){
        NSLog(@"answerAction");
    }
}
#endif
 */
- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error
{
    NSLog(@"register failed %@", [error localizedDescription]);
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken
{
    [[FIRAuth auth] setAPNSToken:deviceToken type:FIRAuthAPNSTokenTypeProd];
//    [[FIRAuth auth] setAPNSToken:deviceToken type:FIRAuthAPNSTokenTypeSandbox];
    const unsigned* tokenBytes = [deviceToken bytes];
    NSString* deviceTokenString = [NSString stringWithFormat:@"%08x%08x%08x%08x%08x%08x%08x%08x",
                                   ntohl(tokenBytes[0]), ntohl(tokenBytes[1]), ntohl(tokenBytes[2]),
                                   ntohl(tokenBytes[3]), ntohl(tokenBytes[4]), ntohl(tokenBytes[5]),
                                   ntohl(tokenBytes[6]), ntohl(tokenBytes[7])];
    NSLog(@"deviceTokenString%@", deviceTokenString);
    [devicetokenArray removeAllObjects];
    [devicetokenArray addObject:deviceTokenString];
    [[NSUserDefaults standardUserDefaults]setObject:deviceTokenString forKey:@"DToken"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
}

-(void)userNotificationCenter:(UNUserNotificationCenter* )center willPresentNotification:(UNNotification* )notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler{
    NSLog(@"Userinfo1234 %@",notification.request.content.userInfo);
    NSLog(@"scope134 %@",[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"gcm.notification.notification_type"]);
    completionHandler(UNNotificationPresentationOptionAlert);
}
//-(void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler{
//    NSLog(@"Userinfo %@",notification.request.content.userInfo);
//    UIApplication *application = [UIApplication sharedApplication];
//
//    if (application.applicationState==UIApplicationStateActive)
//    {
//        NSArray* foo = [[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
//        NSString* firstBit = [foo objectAtIndex: 0];
//        NSLog(@"firstBit:%@",firstBit);
//        if ([firstBit isEqualToString:@"Video conversion has been completed"]){                 //MARK: QA Fixes
//            [[NSNotificationCenter defaultCenter] postNotificationName:@"NotificationIdentifier" object:nil];
//        }else if(![currentChater isEqualToString:firstBit]){
//            [self addMessageFromRemoteNotification:notification.request.content.userInfo];
//        }
//        else{
//            showNotificationFlag=NO;
//        }
//        
//    }
//    else
//    {
//        
//        
//        
//        if([[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"notification"] || [[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"admin"])
//        {
//            UINavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
//            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
//            [vc pushViewController:NotificationPageObj animated:YES];
//            [NotificationPageObj release];
//        }
//        else
//        {
//            [tabViewControllerObj.tabBarController selectTab:3];
//        }
//        
//        
//    }
//    completionHandler(UNNotificationPresentationOptionAlert);
//}

-(void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler{

    NSLog(@"Userinfo %@",response.notification.request.content.userInfo);

    if ([UIApplication sharedApplication].applicationState==UIApplicationStateActive)
//    {
//        NSDictionary *alertDict = [[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"];
//        NSString *alertTitle = [alertDict objectForKey:@"title"]; // or use "body" if needed
//        NSArray *foo = [alertTitle componentsSeparatedByString:@" : "];
//        NSString *firstBit = foo.count > 0 ? foo[0] : nil;
//        NSLog(@"firstBit:%@", firstBit);
////        NSArray* foo = [[[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
////        NSString* firstBit = [foo objectAtIndex: 0];
////        NSLog(@"firstBit:%@",firstBit);
//        //showNotificationFlag = Yess; //Call Function
//        //else showNotificationFlag = Yes
//        //        if(showNotificationFlag){
//        if ([firstBit containsString:@"started following you"] || [firstBit containsString:@"liked your product"]) {
//            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
//            [defaults setObject:@"notification" forKey:@"page_redirection"];
//            [defaults synchronize];
//
//            AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
//            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
//            [vc pushViewController:NotificationPageObj animated:YES];
//            [NotificationPageObj release];
//        }else if(![currentChater isEqualToString:firstBit]){
//            [self addMessageFromRemoteNotification:response.notification.request.content.userInfo];
//        }else{
//            showNotificationFlag=NO;
//        }
//        //        [self addMessageFromRemoteNotification:userInfo];
//        
//    }
    {
        if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"notification"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"admin"])
        {
            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
            [defaults setObject:@"notification" forKey:@"page_redirection"];
            [defaults synchronize];

            AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [vc pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
        }
        else
        {
            NSDictionary *alertDict = [[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"];
            NSString *alertTitle = [alertDict objectForKey:@"title"]; // or use "body" if needed
            NSArray *foo = [alertTitle componentsSeparatedByString:@" : "];
            NSString *firstBit = foo.count > 0 ? foo[0] : nil;
            NSLog(@"firstBit:%@", firstBit);

            if ([firstBit containsString:@"started following you"] || [firstBit containsString:@"liked your product"]) {
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"notification" forKey:@"page_redirection"];
                [defaults synchronize];

                AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
                NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
                [vc pushViewController:NotificationPageObj animated:YES];
                [NotificationPageObj release];
            }else{
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"message" forKey:@"page_redirection"];
                [defaults synchronize];
                [tabViewControllerObj.tabBarController selectTab:3];
            }
        }
        
        
    }
    else
    {
        if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"notification"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"admin"])
        {
            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
            [defaults setObject:@"notification" forKey:@"page_redirection"];
            [defaults synchronize];

            AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [vc pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
        }
        else
        {
            NSDictionary *alertDict = [[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"];
            NSString *alertTitle = [alertDict objectForKey:@"title"]; // or use "body" if needed
            NSArray *foo = [alertTitle componentsSeparatedByString:@" : "];
            NSString *firstBit = foo.count > 0 ? foo[0] : nil;
            NSLog(@"firstBit:%@", firstBit);

            if ([firstBit containsString:@"started following you"] || [firstBit containsString:@"liked your product"]) {
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"notification" forKey:@"page_redirection"];
                [defaults synchronize];

                AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
                NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
                [vc pushViewController:NotificationPageObj animated:YES];
                [NotificationPageObj release];
            }else{
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"message" forKey:@"page_redirection"];
                [defaults synchronize];
                [tabViewControllerObj.tabBarController selectTab:3];
            }
        }
        
        
    }

    
}
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler{
    
}

- (void)application:(UIApplication*)application didReceiveRemoteNotification:(NSDictionary*)userInfo
{
    NSLog(@"Received notification: %@", userInfo);
    NSLog(@"Received notification: %@", [userInfo objectForKey:@"aps"]);
    NSLog(@"Received notification: %@", [[userInfo objectForKey:@"aps"] objectForKey:@"alert"]);
    NSLog(@"currentChater:%@",currentChater);
//    [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
    
    //notificationredirectionFlag
    
    if (application.applicationState==UIApplicationStateActive)
    {
        NSArray* foo = [[[userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
        NSString* firstBit = [foo objectAtIndex: 0];
        NSLog(@"firstBit:%@",firstBit);
        //showNotificationFlag = Yess; //Call Function
        //else showNotificationFlag = Yes
//        if(showNotificationFlag){
        if(![currentChater isEqualToString:firstBit]){
        [self addMessageFromRemoteNotification:userInfo];
        }else{
            showNotificationFlag=NO;
        }
//        [self addMessageFromRemoteNotification:userInfo];

    }
    else
    {
        if([[[userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"notification"] || [[[userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"admin"])
        {
        AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
        NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
        [vc pushViewController:NotificationPageObj animated:YES];
        [NotificationPageObj release];
        }
        else
        {
            [tabViewControllerObj.tabBarController selectTab:3];
        }


    }
}
- (void)applicationWillResignActive:(UIApplication *)application
{
    
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    [UIApplication sharedApplication].applicationIconBadgeNumber=0;
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
    
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
    [UIApplication sharedApplication].applicationIconBadgeNumber=0;
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else{
    [self performSelectorOnMainThread:@selector(resetBadgeId) withObject:nil waitUntilDone:YES];

    }
//    [FBSDKAppEvents activateApp];

    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    
}
@end
