//
//  ItemDetailPage.m
//  HSJoysale
//
//  Created by BTMANI on 02/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//


#import "ItemDetailPage.h"
#import <CoreLocation/CoreLocation.h>
#import "OmniGrid.h"
#import "NSString+FontAwesome.h"
#import "welcomeScreen.h"
#import "CommentPage.h"
#import "AddProductDetails.h"
#import "MessageDetailPage.h"
#import "createPromotion.h"
#import "PromotionDetail.h"
#import "TabViewController.h"
#import "selectShipping.h"
#import "AddEditAddress.h"
#import "NSDate+DateMath.h"
#import "TPFloatRatingView.h"
#import "NSString+HTML.h"
#import "NSString_stripHtml.h"
#import "InsightsPage.h"
//#import "YoutubePlayPage.h"
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <Social/Social.h>
#import "ProfileDetailPage.h"
#import "AddressScrollPage.h"
#import "CheckoutPage.h"

#import "StoryAllViewController.h"





@interface ItemDetailPage ()<FBSDKSharingDelegate>
{
    UIToolbar *numberToolbar;
}
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]
@end

@implementation ItemDetailPage
@synthesize bannerView1;
@synthesize videoPage;
@synthesize product_Id;
@synthesize seller_Id;
@synthesize category_id;
@synthesize subcategory_id;
@synthesize productName;
@synthesize productPrice;
@synthesize itsLiked;


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}
-(NSString *)getAddressFromLatLon:(double)pdblLatitude withLongitude:(double)pdblLongitude
{
    return 0;
}

#pragma mark - View did Load

- (void)viewDidLoad
{
    [self loadingIndicator];
    [self centerLoadig];
    //NSLog(@"viewDidLoad detail");
    [UIMenuController sharedMenuController].menuVisible = NO;  //do not display the menu
    [UIApplication sharedApplication].statusBarHidden = NO;
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
//    if ([[self safeObjectInDetailPageArrayForKey:@"item_approve"]intValue]==1) {
//        itemEnableFlag = YES;
//    }
    _playerView.hidden = true;

    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.navigationController setNavigationBarHidden:NO];
    });
    //    self.navigationController.interactivePopGestureRecognizer.delegate = self;
    
    //Initialization
    moreItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    relatedItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    currentItemsArray = [[NSMutableArray alloc]initWithCapacity:0];         //MARK: New custom work
    StreamPlayImageArray = [[NSMutableArray alloc]initWithCapacity:0];
    locationnameArray = [[NSMutableArray alloc]init];
    dateFormatter=[[NSDateFormatter alloc]init];
    // makeAnOfferTxtView = [[UITextView alloc] init];
    dateFormatter1=[[NSDateFormatter alloc]init];
    [dateFormatter1 setLocale:[NSLocale currentLocale]];
    [dateFormatter1 setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    //Properties
    [mainPageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-heightChange)];
    [mainPageScrollView setDelegate:self];
    [mainPageScrollView setBackgroundColor:BackGroundColor];
    
    makeAnOfferBG.hidden = YES;
    typeYourOfferTxtView.delegate = self;
    makeAnOfferTxtView.delegate = self;
    
    //Makeoffer price button
    numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, 320, 50)];
    numberToolbar.barStyle = UIBarStyleBlackTranslucent;
    numberToolbar.barTintColor=AppThemeColor;
    [numberToolbar sizeToFit];
    UIBarButtonItem *rightButton = [[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(doneWithNumberPad)];
    UIBarButtonItem *flex = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:self action:nil] autorelease];
    
    [rightButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                         [UIFont fontWithName:appFontBold size:15.0], NSFontAttributeName,
                                         whitecolor, NSForegroundColorAttributeName,
                                         nil] forState:UIControlStateNormal];
    numberToolbar.items = [NSArray arrayWithObjects:flex, rightButton, nil];
    typeYourOfferTxtView.tag = 10;
    typeYourOfferTxtView.inputAccessoryView = numberToolbar;
    numberToolbar.hidden = YES;
    //    [makeoffersendBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [makeoffersendBtn setBackgroundColor:AppThemeColor];
    dispatch_async(dispatch_get_main_queue(), ^{
        [makeoffersendBtn setImage:[UIImage imageNamed:@"send_icon_24.png"] forState:UIControlStateNormal];
    });
    [makeoffersendBtn setImageEdgeInsets:UIEdgeInsetsMake(10, 10, 10, 10)];
    if (is_iPhone5)
    {
        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-10, makeoffersendBtn.frame.origin.y, _offerCustomView.frame.size.height-130, 40)];
    }else if (is_iPhone6P){
        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-55, _offerCustomView.frame.size.height-125, 45, 40)];
    }else if(is_iPhoneX){
        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-55, _offerCustomView.frame.size.height-130, 45, 40)];
    }else{
        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-15, _offerCustomView.frame.size.height-120, 45, 40)];
    }
    
    [_offerCustomView addSubview:makeoffersendBtn];
    
    [makeoffersendBtn.layer setCornerRadius:5];
    [makeoffersendBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    
    [makeoffersendBtn.layer setMasksToBounds:YES];
    //Functionalities
    
    itemimageHeight = (delegate.windowHeight)/2.5;
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    
    //Here we are creating the chat for this app
    //socketIO = [[SocketIO alloc] initWithDelegate:self];
//    NSDictionary *properties = [NSDictionary dictionaryWithObjectsAndKeys:
//                                chatURL, NSHTTPCookieDomain,
//                                @"/", NSHTTPCookiePath,
//                                @"auth", NSHTTPCookieName,
//                                @"56cdea636acdf132", NSHTTPCookieValue,
//                                nil];
    //    NSHTTPCookie *cookie = [NSHTTPCookie cookieWithProperties:properties];
    //    NSArray *cookies = [NSArray arrayWithObjects:cookie, nil];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    [dict setObject:@"demo" forKey:@"joinid"];
    
    _moreItemLoader=[[BLMultiColorLoader alloc]init];
    [_moreItemLoader  startAnimation];
    _relatedItemLoader =[[BLMultiColorLoader alloc]init];
    [_relatedItemLoader  startAnimation];
    
    

    //Function Call
    


    
    
    
    [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [lblPlaceholder setFont:[UIFont fontWithName:appFontRegular size:16]];
    [typeYourOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
    
    [super viewDidLoad];
    
    //NSLog(@"Final RESPONSE: %@",delegate.detailPageArray);
}
//MARK: Changes by ARUN
- (void) LoadData
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self barFunction];
        //   [self loadingIndicator];
        [self loadingbuynowIndicator];
        //    if ([self.videoPage isEqualToString:@"false"]){
        //        [self settingSubViewsToMainView];
        //    }
        
        
//        [self performSelectorOnMainThread:@selector(adminchecking) withObject:nil waitUntilDone:YES];
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]]&&[[self safeObjectInDetailPageArrayForKey:@"item_approve"]intValue]==0)
        {
            [self performSelectorOnMainThread:@selector(increaseViewCount) withObject:nil waitUntilDone:YES];
            
            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        else
        {
            
            [self performSelectorOnMainThread:@selector(checkitemstatusapi) withObject:nil waitUntilDone:YES];
            
            
        }
        
        //Functionality
        buyNowFlag=YES; //enable action
        
        //If changes happen in other class it will replace array
        if (reloadFlag)
        {
            reloadFlag = NO;
            [detailItemsArray removeAllObjects];
            [detailItemsArray addObjectsFromArray:delegate.detailPageArray];
        }
        
        //MARK: changes by ARUN
        //    delegate.detailArraySelectedIndex = detailSelectedIndex;
        //    [delegate.detailPageArray removeAllObjects];
        //    [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
        
        
        UILabel *cmtLbl = (UILabel *)[itemDescribtionView viewWithTag:1024];
        //    if ([self.videoPage isEqualToString:@"false"]){
        cmtLbl.text = [NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]];
        //    }
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [makeAnOfferTxtView setTextAlignment:NSTextAlignmentRight];
            [lblPlaceholder setTextAlignment:NSTextAlignmentRight];
            [typeYourOfferTxtView setTextAlignment:NSTextAlignmentRight];
            
        }
        [typeYourOfferTxtView setFrame:CGRectMake(10, typeYourOfferTxtView.frame.origin.y, delegate.windowWidth-20, typeYourOfferTxtView.frame.size.height)];
        [makeAnOfferTxtView setFrame:CGRectMake(5, makeAnOfferTxtView.frame.origin.y, delegate.windowWidth-20, makeAnOfferTxtView.frame.size.height)];
        [lblPlaceholder setFrame:CGRectMake(10, makeAnOfferTxtView.frame.origin.y+8, delegate.windowWidth-20,20)];
        
        //[lblPlaceholder setText:[delegate.languageDict objectForKey:@"type_your_message"]];
        [typeYourOfferTxtView setPlaceholder:[delegate.languageDict objectForKey:@"type_your_offer"]];
        
        //Function call
        [self performSelectorOnMainThread:@selector(adminchecking) withObject:nil waitUntilDone:YES];
        //    if ([self.videoPage isEqualToString:@"false"]){
        [self settingSubViewsToMainView];
        //    }
        [self performSelectorOnMainThread:@selector(stopBuynowLoading) withObject:nil waitUntilDone:YES];
        
    });
    
}

- (id)safeObjectInDetailPageArrayForKey:(NSString *)key {
    if (delegate.detailPageArray.count > 0 && delegate.detailArraySelectedIndex < delegate.detailPageArray.count) {
        NSDictionary *dict = [delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex];
        return [dict objectForKey:key];
    } else {
        //NSLog(@"Error: Array is empty or index is out of bounds");
        return nil; // Return nil or a default value if needed
    }
}
- (NSMutableDictionary *)safeMutableDictionaryForDetailPageArray {
    if (delegate.detailPageArray.count > 0 && delegate.detailArraySelectedIndex < delegate.detailPageArray.count) {
        return [NSMutableDictionary dictionaryWithDictionary:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
    } else {
        //NSLog(@"Error: Array is empty or index is out of bounds");
        return [NSMutableDictionary dictionary]; // Return an empty mutable dictionary
    }
}

- (void)textViewDidChangeSelection:(UITextView *)textView
{
    
    //[textView setSelectedRange:NSMakeRange(NSNotFound, 0)];
}
- (BOOL)canPerformAction:(SEL)action withSender:(id)sender
{
    [UIMenuController sharedMenuController].menuVisible = NO;  //do not display the menu
    [self resignFirstResponder];                      //do not allow the user to selected anything
    return NO;
    
}
- (BOOL)canBecomeFirstResponder {
    return NO;
}
-(void) showPendingapprovalAlert
{
    //    UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
    //                                                                        message:[delegate.languageDict objectForKey:@"Product is waiting for admin Approval"]preferredStyle: UIAlertControllerStyleAlert];
    //    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
    //                                                          style: UIAlertActionStyleDestructive
    //                                                        handler: ^(UIAlertAction *action) {
    //                                                            [self.navigationController popToRootViewControllerAnimated:YES];
    //                                                        }];
    //    [controller addAction: alertAction];
    //    [self presentViewController: controller animated: YES completion: nil];
    
}
-(void)checkitemstatusapi
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@checkItemstatus",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@",restAuth,[self safeObjectInDetailPageArrayForKey:@"id"]];
    
    //NSLog(@"CHECKITEMSTATUSURL: %@", url);
    //NSLog(@"CHECKITEMSTATUSPARAMS: %@", userUpdate);
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
                    {
                        //NSLog(@"%@",responseDictionary);
                        if ([[responseDictionary objectForKey:@"item_approve"]intValue]==0)
                        {
                            itemEnableFlag = NO;
                            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
                            
                        }
                        else
                        {
                            itemEnableFlag = YES;
                            
                        }
                        
                    }
                    else
                    {
                        itemEnableFlag = YES;
                        
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
    [self performSelectorOnMainThread:@selector(increaseViewCount) withObject:nil waitUntilDone:YES];
    if (!callSimilarDataFunction) {
        [self performSelectorOnMainThread:@selector(loadingsimalarPageData) withObject:nil waitUntilDone:YES];

    }else{
        [_moreItemLoader stopAnimation];
        [_relatedItemLoader stopAnimation];

    }
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark View will appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    return UIStatusBarStyleDefault;
}
//- (void)viewWillDisappear:(BOOL)animated{
//    [super viewWillAppear:animated];
//
//    [relatedItemsArray release];
//
//}

-(void)viewWillAppear:(BOOL)animated{
    
//    if ([self.videoPage isEqualToString:@"true"]){
        dispatch_async(dispatch_get_main_queue(), ^{
    //NSLog(@"product_ID-->%@",self.product_Id);
    //MARK: Changes by ARUN
            [self searchbyitemapiCallingFunction:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:self.product_Id];
        });
    
    morePopUpEnable = false;
    moreItemDetailEnable = false;
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
          gradientLayer.frame = self.navigationController.navigationBar.bounds;
          gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor,
                                    (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor ];
          gradientLayer.startPoint = CGPointMake(0.0, 0.5);
          gradientLayer.endPoint = CGPointMake(1.0, 0.5);
          UIGraphicsBeginImageContext(gradientLayer.bounds.size);
          [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
          UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
          UIGraphicsEndImageContext();
          //     [self.navigationController.navigationBar setBottomBorderColor:AppThemeColor height:0.7];
          [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    
    [self setNeedsStatusBarAppearanceUpdate];
    [self.navigationController setNavigationBarHidden:NO];
    [self.view setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    self.edgesForExtendedLayout = UIRectEdgeBottom;
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    

    //NSLog(@"CURRENT RESPONSE: %@",delegate.detailPageArray);

    [super viewWillAppear:YES];
}


#pragma mark appearance

- (void) viewAppearance
{
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
          gradientLayer.frame = self.navigationController.navigationBar.bounds;
          gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor,
                                    (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor ];
          gradientLayer.startPoint = CGPointMake(0.0, 0.5);
          gradientLayer.endPoint = CGPointMake(1.0, 0.5);
          UIGraphicsBeginImageContext(gradientLayer.bounds.size);
          [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
          UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
          UIGraphicsEndImageContext();
          //     [self.navigationController.navigationBar setBottomBorderColor:AppThemeColor height:0.7];
          [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
}

#pragma mark - NavigationView

-(void) barFunction{
    dispatch_async(dispatch_get_main_queue(), ^{
        itemDetailsView = [[UIView alloc]init];
        [itemDetailsView setFrame:CGRectMake(0,0,delegate.windowWidth,44)];
        
        UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
        
        
        
        backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [backBtn setBackgroundColor:clearcolor];
        [backBtn setTag:1000];
        [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,55,40)];
        backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
        [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
        [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
        [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [itemDetailsView addSubview:backBtn];
        
        itemNameLabel = [[[UILabel alloc]init]autorelease];
        [itemNameLabel setNumberOfLines:1];
        [itemNameLabel setBackgroundColor:[UIColor clearColor]];
        [itemNameLabel setTextColor:[UIColor whiteColor]];
        [itemNameLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [itemNameLabel setText:[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]];
        [itemNameLabel setFrame:CGRectMake(45,0,delegate.windowWidth-195,44)];
        [itemNameLabel setBackgroundColor:[UIColor clearColor]];
        [itemDetailsView addSubview:itemNameLabel];
        itemNameLabel.hidden = true;
        //MARK: Changes by ARUN
        //NSLog(@"UserID-->%@ &sellerID-->%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"seller_id"]);
        //    if (self.isfromStory){
        //        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"publisher_id"]])
        //        {
        //            UIButton * editBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        //            [editBtn setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
        //            [editBtn setImage:[UIImage imageNamed:@"editBtn.png"] forState:UIControlStateNormal];
        //            [editBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        //            [editBtn addTarget:self action:@selector(editButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        //            [itemDetailsView addSubview:editBtn];
        //        }
        //        else
        //        {
        //            likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        //            [likeButton setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
        //            if([[self safeObjectInDetailPageArrayForKey:@"liked"] isEqualToString:@"yes"]){
        //                [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
        //            }else{
        //                [likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        //
        //            }
        //            [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateHighlighted];
        //            [likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        //            [likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        //            [itemDetailsView addSubview:likeButton];
        //        }
        //    }else{
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                UIButton * editBtn = [UIButton buttonWithType:UIButtonTypeCustom];
                [editBtn setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
                [editBtn setImage:[UIImage imageNamed:@"editBtn.png"] forState:UIControlStateNormal];
                [editBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
                [editBtn addTarget:self action:@selector(editButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
                [itemDetailsView addSubview:editBtn];
            });
        }
        else
        {
            likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
            [likeButton setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
            if([[self safeObjectInDetailPageArrayForKey:@"liked"] isEqualToString:@"yes"]){
                [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
            }else{
                [likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
                
            }
            if ([self.itsLiked isEqualToString:@"true"]){
                Likeflag = YES;
            }else{
                Likeflag = NO;
            }
            [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateHighlighted];
            [likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
            [likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
            [itemDetailsView addSubview:likeButton];
        }
        //    }
        
        
        
        UIButton * shareButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [shareButton setFrame:CGRectMake(delegate.windowWidth-90,5,40,34)];
        [shareButton addTarget:self action:@selector(shareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        [shareButton setImage:[UIImage imageNamed:@"share.png"] forState:UIControlStateNormal];
        [shareButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [itemDetailsView addSubview:shareButton];
        
        UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,5,40,34)];
        [moreBtn addTarget:self action:@selector(morePopUpNew) forControlEvents:UIControlEventTouchUpInside];
        [moreBtn setImage:[UIImage imageNamed:@"option_black.png"] forState:UIControlStateNormal];
        [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [itemDetailsView addSubview:moreBtn];
        
        [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:itemDetailsView]autorelease], nil]];
    });
}
#pragma mark  Navigation view ButtonAction
-(void) backBtnTapped
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSObject cancelPreviousPerformRequestsWithTarget:self];
        if ([self.videoPage isEqualToString:@"true"]){
            self.navigationController.navigationBarHidden = YES;
            self.tabBarController.tabBar.hidden = YES;
        }else{
            [self.tabBarController.tabBar setHidden:NO];
            [delegate.tabViewControllerObj.tabBarController showNewTabBar];
            [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
        }
        
        if([delegate.fromAddproduct isEqualToString:@"YES"]){
            delegate.fromAddproduct = @"NO";
            [self.navigationController popToRootViewControllerAnimated:YES];
        }else{
            if ([self.navigationController isEqual:nil]){
                //NSLog(@"nav is nil");
            }else{
                [self.navigationController popViewControllerAnimated:YES];
//                [delegate goToHomePage];
            }
            
        }
    });
}

-(void)videogesterAction:(UITapGestureRecognizer *) sender
{
    StoryAllViewController *story = [[StoryAllViewController alloc]init];
    story.videoId = self.video_id;
    story.hts_Video_passingParams = restAuth;
    //NSLog(@"WORKING_>>>%@",[NSString stringWithFormat:@"%@", self.video_id]);
    [self.navigationController pushViewController:story animated:NO];
    [story release];
}

-(void)shareBtnTapped
{
    NSString * productURLString = [[self safeObjectInDetailPageArrayForKey:@"product_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];

    NSArray * activityItems = @[[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]],[NSURL URLWithString:productURLString]];
    NSArray * applicationActivities = nil;
    NSArray * excludeActivities = @[UIActivityTypeAssignToContact, UIActivityTypeCopyToPasteboard, UIActivityTypePostToWeibo, UIActivityTypePrint, UIActivityTypeMessage];
    
    UIActivityViewController * activityController = [[[UIActivityViewController alloc] initWithActivityItems:activityItems applicationActivities:applicationActivities] autorelease];
    activityController.excludedActivityTypes = excludeActivities;
    [self.view.window.rootViewController presentViewController:activityController animated:YES completion:nil];
}
-(void)facebookShare{
    FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
    content.contentURL = [NSURL URLWithString:[self safeObjectInDetailPageArrayForKey:@"product_url"]];
    content.quote = [NSString stringWithFormat:@"%@", [delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]];

    FBSDKShareDialog *dialog = [FBSDKShareDialog showFromViewController:self withContent:content delegate:self];
    dialog.fromViewController = self;
    dialog.shareContent = content;
    dialog.mode = FBSDKShareDialogModeShareSheet;
    dialog.delegate = self; // Set the delegate
    [dialog show];
    [content release];

}
-(void)whatsappShare{
    NSString * msg = [NSString stringWithFormat:@"%@ \n %@",[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]],[self safeObjectInDetailPageArrayForKey:@"product_url"]];
    NSString * urlWhats = [NSString stringWithFormat:@"whatsapp://send?text=%@",msg];
    
    
    NSURL *whatsappURL = [NSURL URLWithString:[urlWhats stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]];

    if ([[UIApplication sharedApplication] canOpenURL: whatsappURL]) {
        [[UIApplication sharedApplication] openURL:whatsappURL options:@{} completionHandler:nil];
    } else {

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"whatsapp_installed"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

    }
    
}
-(void)twitterShare{
    NSString * msg = [NSString stringWithFormat:@"%@ \n %@",[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]],[self safeObjectInDetailPageArrayForKey:@"product_url"]];
    NSString * urlWhats = [NSString stringWithFormat:@"twitter://post?message=%@",msg];
    NSURL *twitterURL = [NSURL URLWithString:[urlWhats stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]];
    if ([[UIApplication sharedApplication] canOpenURL: twitterURL]) {
        [[UIApplication sharedApplication] openURL:twitterURL options:@{} completionHandler:nil];
    } else {
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"twitter_installed"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
}
}

#pragma mark  More button actions

-(void) MoreBtnPopup
{
    if (!morePopUpEnable){
        morePopUpEnable = true;
        MoreViewPopup = [[[UIView alloc] init] autorelease];
        [MoreViewPopup setFrame:CGRectMake(0, -20, delegate.windowWidth, delegate.windowHeight+20)];
        [MoreViewPopup setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
        //    [UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]
        
        self.popup = [KOPopupView popupView];
        [self.popup hideAnimated:YES];
        [self.popup.handleView addSubview:MoreViewPopup];
        MoreViewPopup.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                           self.popup.handleView.frame.size.height/2.0);
        
        UIButton * closepopupBtn = [[[UIButton alloc] init] autorelease];
        [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
        [MoreViewPopup addSubview:closepopupBtn];
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
        {
            UIButton * soldBtn = [[[UIButton alloc] init] autorelease];
            [soldBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
            [soldBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [soldBtn setBackgroundColor:opwhitecolor];
            if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
                [soldBtn setTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] forState:UIControlStateNormal];
                [soldBtn addTarget:self action:@selector(markAsSold) forControlEvents:UIControlEventTouchUpInside];
            }else{
                [soldBtn setTitle:[delegate.languageDict objectForKey:@"back_to_sale"] forState:UIControlStateNormal];
                [soldBtn addTarget:self action:@selector(backToSale) forControlEvents:UIControlEventTouchUpInside];
            }
            [soldBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [soldBtn.layer setCornerRadius:2];
            [soldBtn.layer setMasksToBounds:YES];
            [MoreViewPopup addSubview:soldBtn];
            
            UIButton * DeleteBtn = [[[UIButton alloc] init] autorelease];
            [DeleteBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
            [DeleteBtn addTarget:self action:@selector(deleteProduct) forControlEvents:UIControlEventTouchUpInside];
            [DeleteBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [DeleteBtn setBackgroundColor:opwhitecolor];
            [DeleteBtn setTitle:[delegate.languageDict objectForKey:@"delete_product"] forState:UIControlStateNormal];
            [DeleteBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [DeleteBtn.layer setCornerRadius:2];
            [DeleteBtn.layer setMasksToBounds:YES];
            [MoreViewPopup addSubview:DeleteBtn];
        }
        else{
            
            UIButton * makeOfferBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [makeOfferBtn setBackgroundColor:opwhitecolor];
            [makeOfferBtn setTitle:[delegate.languageDict objectForKey:@"make_an_offer"] forState:UIControlStateNormal];
            [makeOfferBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [makeOfferBtn.layer setCornerRadius:2];
            [makeOfferBtn.layer setMasksToBounds:YES];
            //        if (is_iPhoneX) {
            //            [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-270, delegate.windowWidth-20, 60)];
            //        }else{
            [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-280, delegate.windowWidth-20, 60)];
            // }
            [makeOfferBtn addTarget:self action:@selector(makeAnOfferPopup) forControlEvents:UIControlEventTouchUpInside];
            [makeOfferBtn setTitleColor:headercolor forState:UIControlStateNormal];
//            //NSLog(@"[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
            if ([[[self safeObjectInDetailPageArrayForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
            {
                [MoreViewPopup addSubview:makeOfferBtn];
            }
            else
            {
            }
            
            UIButton * createExchangeBtn = [[[UIButton alloc] init] autorelease];
            [createExchangeBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
            [createExchangeBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [createExchangeBtn addTarget:self action:@selector(swapButtonTapped) forControlEvents:UIControlEventTouchUpInside];
            [createExchangeBtn setBackgroundColor:opwhitecolor];
            [createExchangeBtn setTitle:[delegate.languageDict objectForKey:@"create_exchange"] forState:UIControlStateNormal];
            [createExchangeBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [createExchangeBtn.layer setCornerRadius:2];
            [createExchangeBtn.layer setMasksToBounds:YES];
            
            if ([[[self safeObjectInDetailPageArrayForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
            {
                [MoreViewPopup addSubview:createExchangeBtn];
            }else{
                if ([[[self safeObjectInDetailPageArrayForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
                {
                    [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
                }
                
            }
            
            reportBtn = [[[UIButton alloc] init] autorelease];
            [reportBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
            [reportBtn addTarget:self action:@selector(reportThisItem) forControlEvents:UIControlEventTouchUpInside];
            [reportBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [reportBtn setBackgroundColor:opwhitecolor];
            [reportBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [reportBtn.layer setCornerRadius:2];
            [reportBtn.layer setMasksToBounds:YES];
            
            if ([[[self safeObjectInDetailPageArrayForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
            }
            else
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_product"] forState:UIControlStateNormal];
            }
            [MoreViewPopup addSubview:reportBtn];
        }
        UIButton * cancelBtn = [[[UIButton alloc] init] autorelease];
        [cancelBtn setFrame:CGRectMake(10, delegate.windowHeight-80, delegate.windowWidth-20, 60)];
        [cancelBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
        [cancelBtn setBackgroundColor:AppThemeColor];
        [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
        [cancelBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [cancelBtn.layer setCornerRadius:2];
        [cancelBtn.layer setMasksToBounds:YES];
        [MoreViewPopup addSubview:cancelBtn];
        [self.popup show];
    }
}


-(void)morePopUpNew{
    
    
    
    if (!morePopUpEnable){
        morePopUpEnable = true;
    
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        morePopUpEnable = false;
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
        {
            if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    [self.view endEditing:YES];
                    [self markAsSold];
                    morePopUpEnable = false;

                }]];
                
            }else{
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"back_to_sale"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self backToSale];
                }]];
            }
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"delete_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                morePopUpEnable = false;
                [self.view endEditing:YES];
                [self deleteProduct];
            }]];
        }else{
            if ([[[self safeObjectInDetailPageArrayForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
            {
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"make_an_offer"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self makeAnOfferPopup];
                }]];
            }
            
            if ([[[self safeObjectInDetailPageArrayForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
            {
               
                 [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"create_exchange"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                     morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self swapButtonTapped];
                }]];
            }

            if ([[[self safeObjectInDetailPageArrayForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"undo_report"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self reportThisItem];
                }]];
                
            }else{
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"report_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self reportThisItem];
                }]];
            }
                
        }
        
        // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
    }
}
-(void) adminchecking
{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[theApp gettingLanguageCode]];
    //NSLog(@"ADMINDATASURL: %@", url);
    //NSLog(@"ADMINDATASPARAMS: %@", userUpdate);
        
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
                    

                    adsenseid =  [[responseDictionary objectForKey:@"result"] objectForKey:@"mobile_ad_sense_ios"];
                    
                    adsensenable = [[responseDictionary objectForKey:@"result"] objectForKey:@"adsense_status"];
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsense_status"] isEqualToString:@"enable"]){
                        delegate.addSenseFlag = YES;
                        [self settingSubViewsToMainView];
                    }else{
                        delegate.addSenseFlag = NO;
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
-(void)closePopup{
    morePopUpEnable = false;
    [self.popup hideAnimated:TRUE];
}

-(void) ShowMorePopup{
    [self.popup show];
}
#pragma mark Attribute string size calculation

- (CGFloat)heightForAttributedString:(NSAttributedString *)text maxWidth:(CGFloat)maxWidth {
    if ([text isKindOfClass:[NSString class]] && !text.length) {
        // no text means no height
        return 0;
    }
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
    CGSize size = [text boundingRectWithSize:CGSizeMake(maxWidth, 10000) options:options context:nil].size;
    
    CGFloat height = size.height + 1; // add 1 point as padding
    
    //NSLog(@"%f",height);
    if(height<30)
    {
        height = 30;
    }else{
        height += 30;
    }
    return height;
}

#pragma mark - Item Detail Page Design

-(void) settingSubViewsToMainView
{
    [mainPageScrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
 //   [currentItemsArray addObject:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
    
    //NSLog(@"CURRENTINDEX: %@",currentItemsArray);
  //  NSDictionary *firstDictionary = [currentItemsArray firstObject];
    //Image Displaying Part
    {
        itemImageScrollView = [[UIScrollView alloc]init];
        [itemImageScrollView setBackgroundColor:[UIColor clearColor]];
        [itemImageScrollView setPagingEnabled:YES];
        [itemImageScrollView setDelegate:self];
        [itemImageScrollView setTag:1212];
        [mainPageScrollView addSubview:itemImageScrollView];
        
        float maxHeight = 0;
        if (delegate.detailPageArray.count > 0 && delegate.detailArraySelectedIndex < delegate.detailPageArray.count) {
            self.video_id = [self safeObjectInDetailPageArrayForKey:@"video_id"];
        } else {
            // Handle the case where the array is empty or the index is out of bounds
            //NSLog(@"Error: Array is empty or index is out of bounds");
            self.video_id = nil; // Or any other default value
            // You might also want to show an alert or take another appropriate action
        }
        if ([self.videoPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]==0){
                UIImageView * ThumImageView = [[[UIImageView alloc]init]autorelease];
                       [ThumImageView setBackgroundColor:whitecolor];
                       [ThumImageView setContentMode:UIViewContentModeScaleAspectFill];
                       ThumImageView.layer.masksToBounds=YES;
                       [ThumImageView setFrame:CGRectMake(0, 0, delegate.windowWidth, 350)];
                       [ThumImageView setTag:2000];
                       [ThumImageView setUserInteractionEnabled:YES];
                       UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videogesterAction:)];
                       [ThumImageView addGestureRecognizer:imagegesture];
                NSString * typeString = [self safeObjectInDetailPageArrayForKey:@"stream_thumbnail"];
                if ([self.itemPage isEqualToString:@"true"]){
                    [ThumImageView sd_setImageWithURL:[NSURL URLWithString:typeString] placeholderImage:nil];
                }else{
                    [ThumImageView sd_setImageWithURL:[NSURL URLWithString:typeString] placeholderImage:nil];
                }
                       
                [itemImageScrollView addSubview:ThumImageView];
                
                UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                [playIconView setFrame:CGRectMake((ThumImageView.frame.size.width/2) -20,(ThumImageView.frame.size.height/2)-60, 40, 40)];
                [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                [ThumImageView addSubview:playIconView];
                [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
                [itemImageScrollView setContentSize:CGSizeMake([[self safeObjectInDetailPageArrayForKey:@"photos"]count]*delegate.windowWidth,0)];
            }else{
   //             NSMutableArray * photosArray = [[NSMutableArray alloc]init];
         //       NSString *thumbUrl = [NSString stringWithFormat:@"%@%@%@",VideoPlay_URL,THUMB_PATH,self.stream_thum];
                NSString *thumbUrl = [self safeObjectInDetailPageArrayForKey:@"stream_thumbnail"];
                [StreamPlayImageArray removeAllObjects];
                if ([self.itemPage isEqualToString:@"true"]){
                    [StreamPlayImageArray addObject:thumbUrl];
                }else{
                    [StreamPlayImageArray addObject:thumbUrl];
                }
                for (NSDictionary *photoDict in [self safeObjectInDetailPageArrayForKey:@"photos"]) {
                    NSString *url350 = photoDict[@"item_url_main_350"];
                        // Check if the value is not nil before adding it to the new array
                        if (url350 != nil) {
                            [StreamPlayImageArray addObject:url350];
                        }
                }
                //NSLog(@"PhotosArray: %@",StreamPlayImageArray);
                for (int i=0; i<[StreamPlayImageArray count];i++)
                {
                    UIImageView * itemImageView = [[[UIImageView alloc]init]autorelease];
                    [itemImageView setBackgroundColor:whitecolor];
                    [itemImageView setContentMode:UIViewContentModeScaleAspectFill];
                    itemImageView.layer.masksToBounds=YES;
                    [itemImageView setFrame:CGRectMake((i*delegate.windowWidth),0,delegate.windowWidth,itemimageHeight)];
                    [itemImageView setBackgroundColor:whitecolor];
                    [itemImageView setTag:1000+i];
                    [itemImageView setUserInteractionEnabled:YES];
                    
                    if (i==0)
                    {
                        [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[StreamPlayImageArray objectAtIndex:i]]]completed:^(UIImage *image, NSError* error, SDImageCacheType cacheType, NSURL *imageURL)
                         {
                             pagenumber = i;
                         }];
                        UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                        [playIconView setFrame:CGRectMake((itemImageView.frame.size.width/2) -20,(itemImageView.frame.size.height/2)-40, 40, 40)];
                        [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                        [itemImageView addSubview:playIconView];
                        UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videogesterAction:)];
                        [itemImageView addGestureRecognizer:imagegesture];
                    }
                    else
                    {
                        [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[StreamPlayImageArray objectAtIndex:i]]]];
                        UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imagegesterAction:)];
                        [itemImageView addGestureRecognizer:imagegesture];
                    }
                    itemImageView.frame = CGRectMake(delegate.windowWidth*i,0,delegate.windowWidth,itemimageHeight);
                    maxHeight = itemimageHeight;
                    [itemImageScrollView addSubview:itemImageView];
                }
                [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
                [itemImageScrollView setContentSize:CGSizeMake([StreamPlayImageArray count]*delegate.windowWidth,0)];
            }
            //NSLog(@"DETAILSARRAY: %@",delegate.detailPageArray);
            
        }
        else if ([self.itemPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]==0){
                UIImageView * ThumImageView = [[[UIImageView alloc]init]autorelease];
                       [ThumImageView setBackgroundColor:whitecolor];
                       [ThumImageView setContentMode:UIViewContentModeScaleAspectFill];
                       ThumImageView.layer.masksToBounds=YES;
                       [ThumImageView setFrame:CGRectMake(0, 0, delegate.windowWidth, 350)];
                       [ThumImageView setTag:2001];
                       [ThumImageView setUserInteractionEnabled:YES];
                       UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videogesterAction:)];
                       [ThumImageView addGestureRecognizer:imagegesture];
                NSString *thumbUrl = [self safeObjectInDetailPageArrayForKey:@"stream_thumbnail"];
                if ([self.itemPage isEqualToString:@"true"]){
                    [ThumImageView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:nil];
                }else{
                    [ThumImageView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:nil];
                }
                       
                [itemImageScrollView addSubview:ThumImageView];
                
                UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                [playIconView setFrame:CGRectMake((ThumImageView.frame.size.width/2) -20,(ThumImageView.frame.size.height/2)-60, 40, 40)];
                [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                [ThumImageView addSubview:playIconView];
                [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
                [itemImageScrollView setContentSize:CGSizeMake([[self safeObjectInDetailPageArrayForKey:@"photos"]count]*delegate.windowWidth,0)];
            }else{
   //             NSMutableArray * photosArray = [[NSMutableArray alloc]init];
                NSString *thumbUrl = [self safeObjectInDetailPageArrayForKey:@"stream_thumbnail"];
                [StreamPlayImageArray removeAllObjects];
                if ([self.itemPage isEqualToString:@"true"]){
                    //NSLog(@"STREAMURL: %@",self.stream_thum);
                    [StreamPlayImageArray addObject:self.stream_thum];
                }else{
                    [StreamPlayImageArray addObject:thumbUrl];
                }
                for (NSDictionary *photoDict in [self safeObjectInDetailPageArrayForKey:@"photos"]) {
                    NSString *url350 = photoDict[@"item_url_main_350"];
                        // Check if the value is not nil before adding it to the new array
                        if (url350 != nil) {
                            [StreamPlayImageArray addObject:url350];
                        }
                }
                //NSLog(@"PhotosArray: %@",StreamPlayImageArray);
                for (int i=0; i<[StreamPlayImageArray count];i++)
                {
                    UIImageView * itemImageView = [[[UIImageView alloc]init]autorelease];
                    [itemImageView setBackgroundColor:whitecolor];
                    [itemImageView setContentMode:UIViewContentModeScaleAspectFill];
                    itemImageView.layer.masksToBounds=YES;
                    [itemImageView setFrame:CGRectMake((i*delegate.windowWidth),0,delegate.windowWidth,itemimageHeight)];
                    [itemImageView setBackgroundColor:whitecolor];
                    [itemImageView setTag:1000+i];
                    [itemImageView setUserInteractionEnabled:YES];
                    
                    if (i==0)
                    {
                        [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[StreamPlayImageArray objectAtIndex:i]]]completed:^(UIImage *image, NSError* error, SDImageCacheType cacheType, NSURL *imageURL)
                         {
                             pagenumber = i;
                         }];
                        UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                        [playIconView setFrame:CGRectMake((itemImageView.frame.size.width/2) -20,(itemImageView.frame.size.height/2)-40, 40, 40)];
                        [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                        [itemImageView addSubview:playIconView];
                        UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videogesterAction:)];
                        [itemImageView addGestureRecognizer:imagegesture];
                    }
                    else
                    {
                        [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[StreamPlayImageArray objectAtIndex:i]]]];
                        UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imagegesterAction:)];
                        [itemImageView addGestureRecognizer:imagegesture];
                    }
                    itemImageView.frame = CGRectMake(delegate.windowWidth*i,0,delegate.windowWidth,itemimageHeight);
                    maxHeight = itemimageHeight;
                    [itemImageScrollView addSubview:itemImageView];
                }
                [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
                [itemImageScrollView setContentSize:CGSizeMake([StreamPlayImageArray count]*delegate.windowWidth,0)];
            }
            //NSLog(@"DETAILSARRAY: %@",delegate.detailPageArray);
            
        }
        else{
            for (int i=0; i<[[self safeObjectInDetailPageArrayForKey:@"photos"]count];i++)
            {
                UIImageView * itemImageView = [[[UIImageView alloc]init]autorelease];
                [itemImageView setBackgroundColor:whitecolor];
                [itemImageView setContentMode:UIViewContentModeScaleAspectFill];
                itemImageView.layer.masksToBounds=YES;
                [itemImageView setFrame:CGRectMake((i*delegate.windowWidth),0,delegate.windowWidth,itemimageHeight)];
                [itemImageView setBackgroundColor:whitecolor];
                [itemImageView setTag:1000+i];
                [itemImageView setUserInteractionEnabled:YES];
                UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imagegesterAction:)];
                [itemImageView addGestureRecognizer:imagegesture];
                
                if (i==0)
                {
                    [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[self safeObjectInDetailPageArrayForKey:@"photos"]objectAtIndex:i] objectForKey:@"item_url_main_350"]]]completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL)
                     {
                         pagenumber = i;
                     }];
                }
                else
                {
                    [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[self safeObjectInDetailPageArrayForKey:@"photos"]objectAtIndex:i] objectForKey:@"item_url_main_350"]]]];
                }
                itemImageView.frame = CGRectMake(delegate.windowWidth*i,0,delegate.windowWidth,itemimageHeight);
                maxHeight = itemimageHeight;
                [itemImageScrollView addSubview:itemImageView];
            }
            [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
            [itemImageScrollView setContentSize:CGSizeMake([[self safeObjectInDetailPageArrayForKey:@"photos"]count]*delegate.windowWidth,0)];
        }
        
        
        
        UIImageView * transparent_img = [[[UIImageView alloc] init] autorelease];
        [transparent_img setImage:[UIImage imageNamed:@"transbg.png"]];
        [transparent_img setFrame:CGRectMake(0,maxHeight-60,delegate.windowWidth,60)];
        [mainPageScrollView addSubview:transparent_img];
        
        UIView * countView = [[[UIView alloc] init] autorelease];
        countView.frame = CGRectMake(12, itemimageHeight-50, 70, 30);
        countView.backgroundColor = LightBlackBGcolor;
        countView.layer.cornerRadius = 15.0f;
        countView.clipsToBounds = true;
        if ([self.videoPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]==0){
                [countView setHidden:YES];
            }
        }
        if ([self.itemPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]==0){
                [countView setHidden:YES];
            }
        }
        
        UIImageView * countIcon = [[[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)] autorelease];
        countIcon.image = [UIImage imageNamed:@"photo_count.png"];
        countIcon.contentMode = UIViewContentModeScaleAspectFit;
        [countView addSubview:countIcon];
        
        galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
        if ([self.videoPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                galleryCountLbl.text = [NSString stringWithFormat:@"1/%lu",[StreamPlayImageArray count]];
            }
        }
        else if ([self.itemPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                galleryCountLbl.text = [NSString stringWithFormat:@"1/%lu",[StreamPlayImageArray count]];
            }
        }
        else{
            galleryCountLbl.text = [NSString stringWithFormat:@"1/%lu",[[self safeObjectInDetailPageArrayForKey:@"photos"]count]];
        }
        [galleryCountLbl setTextColor:[UIColor whiteColor]];
        [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
        [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [countView addSubview:galleryCountLbl];
        if ([self.videoPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                if ([StreamPlayImageArray count]!=1){
                    [mainPageScrollView addSubview:countView];
                }
            }
        }else if ([self.itemPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                if ([StreamPlayImageArray count]!=1){
                    [mainPageScrollView addSubview:countView];
                }
            }
        }
        else{
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=1){
                [mainPageScrollView addSubview:countView];
            }
        }

        
        
        
    
        
        UIView * youtubeView = [[[UIView alloc]init] autorelease];
    
        [youtubeView setFrame:CGRectMake(delegate.windowWidth-150,maxHeight-60,150,60)];

        youtubeView.backgroundColor = clearcolor;

        UIImageView * videoIcon = [[[UIImageView alloc] init] autorelease];
        [videoIcon setImage:[UIImage imageNamed:@"youtube_play.png"]];
        [videoIcon setFrame:CGRectMake(10,15,30,30)];
 //       [youtubeView addSubview:videoIcon];

        UILabel * playVideoLbl = [[[UILabel alloc]init]autorelease];
        [playVideoLbl setText:[delegate.languageDict valueForKey:@"play_video"]];
        [playVideoLbl setTextColor:[UIColor whiteColor]];
        [playVideoLbl setTextAlignment:NSTextAlignmentLeft];
        [playVideoLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [playVideoLbl setFrame:CGRectMake(50,10,150,40)];
  //      [youtubeView addSubview:playVideoLbl];
        
        UIButton * youtubeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [youtubeBtn setBackgroundColor:clearcolor];
      
            [youtubeBtn setFrame:CGRectMake(delegate.windowWidth-150,maxHeight-60,150,60)];
        [youtubeBtn addTarget:self action:@selector(playYoutubeVideo) forControlEvents:UIControlEventTouchUpInside];
        NSString * youtube_link = [self safeObjectInDetailPageArrayForKey:@"youtube_link"];
        if (![youtube_link isEqualToString:@""] && ![youtube_link isEqualToString:@"Json Error"]) {
   //         [mainPageScrollView addSubview:youtubeView];
   //         [mainPageScrollView addSubview:youtubeBtn];
        }
    }
    //Item name and Price Displaying View
    {

        ItemTitleView = [[[UIView alloc]init]autorelease];
        [ItemTitleView setBackgroundColor:[UIColor whiteColor]];
        ItemTitleView.layer.masksToBounds=YES;
        [mainPageScrollView addSubview:ItemTitleView];
        
        NSString * ItemTitleStr = [self safeObjectInDetailPageArrayForKey:@"item_title"];
        
        
        NSAttributedString *tittleattributedString = [[[NSAttributedString alloc]
                                                       initWithData: [ItemTitleStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                       options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                       documentAttributes: nil
                                                       error: nil
                                                      ] autorelease] ;
        
        
        UILabel * ItemTitleLabel = [[[UILabel alloc]init]autorelease];
        [ItemTitleLabel setNumberOfLines:0];
        [ItemTitleLabel setBackgroundColor:clearcolor];
        [ItemTitleLabel setAttributedText:tittleattributedString];
        [ItemTitleLabel setTextColor:headercolor];
        [ItemTitleLabel setFont:[UIFont fontWithName:appFontRegular size:23]];
        [ItemTitleLabel setBackgroundColor:[UIColor clearColor]];
        CGSize itemnameSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:ItemTitleStr font:[UIFont fontWithName:appFontRegular size:23] lableWidth:delegate.windowWidth-80 lableHeight:FLT_MAX];
        [ItemTitleLabel setFrame:CGRectMake(10,10,delegate.windowWidth-80,itemnameSuggestionSize.height)];
        [ItemTitleView addSubview:ItemTitleLabel];
        
        UILabel * productType = [[[UILabel alloc] init] autorelease];
        [productType setFont:[UIFont fontWithName:appFontRegular size:17]];
        [productType setTextColor:whitecolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        
        if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                insightPromotion = TRUE;
                [productType setText:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"promotion_type"]]];
                if([[NSString stringWithFormat:@"\n%@",[self safeObjectInDetailPageArrayForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[self safeObjectInDetailPageArrayForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){

                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                }
            }else{
                insightPromotion = FALSE;

                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
            }
        }else{
            insightPromotion = TRUE;
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
        }
        [productType setFrame:CGRectMake(delegate.windowWidth-productType.intrinsicContentSize.width-15, -2, productType.intrinsicContentSize.width+10, 30)];
        [ItemTitleView addSubview:productType];
        NSArray * currency =[[self safeObjectInDetailPageArrayForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * itemPriceLabel = [[[UILabel alloc]init]autorelease];
        [itemPriceLabel setFont:[UIFont fontWithName:appFontBold size:20]];
        /*
        if ([[self safeObjectInDetailPageArrayForKey:@"price"]floatValue]!=0 || [[self safeObjectInDetailPageArrayForKey:@"price"]floatValue]>=0)
        {
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,[self safeObjectInDetailPageArrayForKey:@"price"]]];
            
        }
            
        else
        {
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
        }
        */
        NSString *productprice = [self safeObjectInDetailPageArrayForKey:@"price"];
        if([productprice isEqual: @"0"] || [productprice integerValue]==0){
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
        }else{
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,[self safeObjectInDetailPageArrayForKey:@"price"]]];
        }
        [itemPriceLabel setTextColor:headercolor];
        [itemPriceLabel setBackgroundColor:[UIColor clearColor]];
        [itemPriceLabel setFrame:CGRectMake(10,ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y+5,delegate.windowWidth-20,25)];
        [ItemTitleView addSubview:itemPriceLabel];
        
        
        //posted time label
        double unixTimeStamp =[[self safeObjectInDetailPageArrayForKey:@"posted_time"] doubleValue];
        NSTimeInterval timeInterval=unixTimeStamp;
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
        NSString *dateString=[dateFormatter1 stringFromDate:date];
        
        UILabel * itemTimeDetailsLabel = [[[UILabel alloc]init]autorelease];
        [itemTimeDetailsLabel setText:[NSDate dateDiff:dateString]];
        [itemTimeDetailsLabel setTextColor:headercolor];
        [itemTimeDetailsLabel setTextAlignment:NSTextAlignmentRight];
        [itemTimeDetailsLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [itemTimeDetailsLabel setFrame:CGRectMake(delegate.windowWidth-200,ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y+5,190,25)];
        [ItemTitleView addSubview:itemTimeDetailsLabel];
        
        UILabel * productconditionlbl = [[[UILabel alloc] init] autorelease];
        [productconditionlbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [productconditionlbl setTextColor:whitecolor];
        [productconditionlbl setBackgroundColor:headercolor];
        [productconditionlbl setTextAlignment:NSTextAlignmentCenter];
        productconditionlbl.layer.cornerRadius=3;
        productconditionlbl.layer.masksToBounds=YES;
        productconditionlbl.numberOfLines=2;
        [productconditionlbl setText:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_condition"]]];
        
        if ([[self safeObjectInDetailPageArrayForKey:@"item_condition"]length]!=0 && ![[self safeObjectInDetailPageArrayForKey:@"item_condition"] isEqualToString:@"0"])
        {
            [productconditionlbl setFrame:CGRectMake(10, itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y+10, productconditionlbl.intrinsicContentSize.width+25, 30)];
        }
        else
        {
            [productconditionlbl setFrame:CGRectMake(10, itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y,0,0)];
        }
        [ItemTitleView addSubview:productconditionlbl];
        
        
        UIView * socialView = [[[UIView alloc] initWithFrame:CGRectMake(0, productconditionlbl.frame.size.height+productconditionlbl.frame.origin.y+5, delegate.windowWidth, 50)] autorelease];
        [socialView setBackgroundColor:whitecolor];
       
        UIButton * facebookBtn = [[[UIButton alloc] init] autorelease];
        [facebookBtn setFrame:CGRectMake(10, 3, 44, 44)];
        [facebookBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [facebookBtn setImage:[UIImage imageNamed:@"social_facebook.png"] forState:UIControlStateNormal];
        [facebookBtn addTarget:self action:@selector(facebookShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:facebookBtn];
        
        UIButton * twitterBtn = [[[UIButton alloc] init] autorelease];
        [twitterBtn setFrame:CGRectMake(facebookBtn.frame.origin.x+55, 3, 44, 44)];
        [twitterBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [twitterBtn setImage:[UIImage imageNamed:@"social_twitter.png"] forState:UIControlStateNormal];
        [twitterBtn addTarget:self action:@selector(twitterShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:twitterBtn];
        
        UIButton * whatsappBtn = [[[UIButton alloc] init] autorelease];
        [whatsappBtn setFrame:CGRectMake(twitterBtn.frame.origin.x+55, 3, 44, 44)];
        [whatsappBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [whatsappBtn setImage:[UIImage imageNamed:@"social_whatsapp.png"] forState:UIControlStateNormal];
        [whatsappBtn addTarget:self action:@selector(whatsappShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:whatsappBtn];
        
        UIButton * moreBtn = [[[UIButton alloc] init] autorelease];
        [moreBtn setFrame:CGRectMake(whatsappBtn.frame.origin.x+55, 3, 44, 44)];
        [moreBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [moreBtn setImage:[UIImage imageNamed:@"social_more.png"] forState:UIControlStateNormal];
        [moreBtn addTarget:self action:@selector(shareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:moreBtn];
        
        [ItemTitleView addSubview:socialView];
        
        UIView * socialViewSeparator = [[[UIView alloc]init]autorelease];
        [socialViewSeparator setFrame:CGRectMake(0,socialView.frame.size.height+socialView.frame.origin.y+10,delegate.windowWidth,5)];
        [socialViewSeparator setBackgroundColor:lineviewColor];
        [ItemTitleView addSubview:socialViewSeparator];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [itemTimeDetailsLabel setFrame:CGRectMake(10,ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y+5,190,25)];
            [itemTimeDetailsLabel setTextAlignment:NSTextAlignmentLeft];
            CGFloat socialViewWidth = moreBtn.frame.origin.x+55;
            [socialView setFrame:CGRectMake(delegate.windowWidth-socialViewWidth, productconditionlbl.frame.size.height+productconditionlbl.frame.origin.y+5, socialViewWidth, 50)];
        }
        
        
        NSArray * filterArray = [self safeObjectInDetailPageArrayForKey:@"filters"];
        UIView * filterView = [[[UIView alloc] init] autorelease] ;
        filterView.frame = CGRectMake(0, socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y+10, delegate.windowWidth, ([filterArray count]*40)+45);

        UILabel * detailHeadLbl = [[[UILabel alloc]init]autorelease];
        [detailHeadLbl setTextColor:headercolor];
        [detailHeadLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [detailHeadLbl setTextAlignment:NSTextAlignmentLeft];
        [detailHeadLbl setText:[delegate.languageDict valueForKey:@"details"]];
        [detailHeadLbl setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 35)];
        [filterView addSubview:detailHeadLbl];
        
        if ([filterArray count] != 0) {
            filterView.backgroundColor = whitecolor;
            [ItemTitleView addSubview:filterView];
            int topPadding = 0;
            for (int i=0; i<filterArray.count; i++)  {
                NSDictionary * filterDict = [filterArray objectAtIndex:i];
                NSString * filter_type = [filterDict valueForKey:@"type"];
                if (i==0) {
                    topPadding = 35;
                }
                UILabel * filterTitleLbl = [[[UILabel alloc]init]autorelease];
                [filterTitleLbl setTextColor:filterHeadercolor];
                [filterTitleLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [filterTitleLbl setTextAlignment:NSTextAlignmentLeft];
                [filterTitleLbl setText:[filterDict valueForKey:@"parent_label"]];
                [filterTitleLbl setFrame:CGRectMake(10, topPadding, (delegate.windowWidth/2)-20, 30)];
                [filterView addSubview:filterTitleLbl];
                
                UILabel * detailLbl = [[[UILabel alloc]init]autorelease];
                [detailLbl setTextColor:headercolor];
                [detailLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [detailLbl setTextAlignment:NSTextAlignmentLeft];
                [detailLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, filterTitleLbl.frame.origin.y, delegate.windowWidth/2, 30)];
                
//                UILabel * childLbl = [[[UILabel alloc]init]autorelease];
//                [childLbl setTextColor:headercolor];
//                [childLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
//                [childLbl setTextAlignment:NSTextAlignmentLeft];
                
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [filterTitleLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, topPadding, delegate.windowWidth/2, 30)];
                    [detailLbl setFrame:CGRectMake(10, filterTitleLbl.frame.origin.y,(delegate.windowWidth/2)-20, 30)];
                    [detailLbl setTextAlignment:NSTextAlignmentRight];
                    [filterTitleLbl setTextAlignment:NSTextAlignmentRight];
                    [detailHeadLbl setTextAlignment:NSTextAlignmentRight];
                }
                
                topPadding = filterTitleLbl.frame.size.height + filterTitleLbl.frame.origin.y+5;
                
                if ([filter_type isEqualToString:@"range"]) {
                    [detailLbl setText:[filterDict valueForKey:@"value"]];
                }else if ([filter_type isEqualToString:@"dropdown"]){
                    [detailLbl setText:[filterDict valueForKey:@"child_label"]];
                }else{
                    [detailLbl setText:[NSString stringWithFormat:@"%@ • %@",[filterDict valueForKey:@"subparent_label"],[filterDict valueForKey:@"child_label"]]];
                    
                  /*  [childLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, detailLbl.frame.origin.y+30, delegate.windowWidth/2, 30)];
                    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                        [childLbl setTextAlignment:NSTextAlignmentRight];
                        [childLbl setFrame:CGRectMake(10, detailLbl.frame.origin.y+30,(delegate.windowWidth/2)-20, 30)];
                    }
                    [childLbl setText:[filterDict valueForKey:@"child_label"]];
                    [filterView addSubview:childLbl];
                    topPadding = childLbl.frame.size.height + childLbl.frame.origin.y+5; */
                }
                [filterView addSubview:detailLbl];
            }
            filterView.frame = CGRectMake(0, socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y+10, delegate.windowWidth, topPadding+10);
        }


        [ItemTitleView setBackgroundColor:whitecolor];
        if ([filterArray count] != 0) {

        [ItemTitleView setFrame:CGRectMake(0,itemImageScrollView.frame.size.height+itemImageScrollView.frame.origin.y,delegate.windowWidth,filterView.frame.size.height+filterView.frame.origin.y)];
        }else{
            [ItemTitleView setFrame:CGRectMake(0,itemImageScrollView.frame.size.height+itemImageScrollView.frame.origin.y,delegate.windowWidth,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y-5)];
        }
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [ItemTitleLabel setFrame:CGRectMake(70,10,delegate.windowWidth-80,itemnameSuggestionSize.height)];
            [ItemTitleLabel setTextAlignment:NSTextAlignmentRight];
            [itemPriceLabel setTextAlignment:NSTextAlignmentRight];
            [productType setFrame:CGRectMake(5, -2, productType.intrinsicContentSize.width+10, 30)];
            if ([[self safeObjectInDetailPageArrayForKey:@"item_condition"]length]!=0 && ![[self safeObjectInDetailPageArrayForKey:@"item_condition"] isEqualToString:@"0"])
            {
                [productconditionlbl setFrame:CGRectMake(delegate.windowWidth-productconditionlbl.intrinsicContentSize.width-25, itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y+10, productconditionlbl.intrinsicContentSize.width+15, 25)];
            }
        }
    }
    
    //add banner
    
    {
        //Banner view
//        if ([[NSString stringWithFormat:@"%@", theApp.adsenseEnable] isEqualToString:@"enable"]) {
        
//        adsensenable
  //  if ([[NSString stringWithFormat:@"%@", adsensenable] isEqualToString:@"enable"]) {

        
        if(delegate.addSenseFlag) {
        delegate.addSenseFlag = YES;
                   bannerMainView = [[[UIView alloc] init] autorelease];
                   [bannerMainView setBackgroundColor:[UIColor whiteColor]];
                   [mainPageScrollView addSubview:bannerMainView];
                   [bannerMainView setHidden:NO];
                   [bannerMainView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,0)];
                   CGFloat width = delegate.windowWidth;
                   bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 0)];
//                   NSString *admob = delegate.admobid;
//                   NSLog(@"valuesssadmob:%@",admob);
                   //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
                   self.bannerView1.adUnitID = @"ca-app-pub-5715282198267632/8221103660";//adsenseKey;
                   bannerView1.rootViewController = self;
                   self.bannerView1.delegate = self;
                   [bannerMainView addSubview:bannerView1];
                   [bannerView1 loadRequest:[GADRequest request]];
    }
   // }
        else{
            bannerMainView = [[[UIView alloc] init] autorelease];
            [bannerMainView setBackgroundColor:[UIColor whiteColor]];
            [mainPageScrollView addSubview:bannerMainView];
            [bannerMainView setHidden:NO];
            [bannerMainView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,0)];
            CGFloat width = delegate.windowWidth;
            bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 0)];
//            NSString *admob = delegate.admobid;
//            NSLog(@"valuesssadmob:%@",admob);
            //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
            self.bannerView1.adUnitID = adsenseid;//adsenseKey;
            bannerView1.rootViewController = self;
            self.bannerView1.delegate = self;
            [bannerMainView addSubview:bannerView1];
            [bannerView1 loadRequest:[GADRequest request]];
        }

    }
    {
        //Item Description With Button Views
        
        itemDescribtionView = [[[UIView alloc]init] autorelease];
        [itemDescribtionView setBackgroundColor:[UIColor whiteColor]];
        [mainPageScrollView addSubview:itemDescribtionView];
        
      NSString * itemDescribtionStr =  [NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_description"]];
        if (![itemDescribtionStr containsString:@"</p>"]) {
            itemDescribtionStr = [NSString stringWithFormat:@"<p>%@</p>",[self safeObjectInDetailPageArrayForKey:@"item_description"]];
        }
        
        NSMutableAttributedString *attributedString = [[[NSMutableAttributedString alloc]
                                                        initWithData: [itemDescribtionStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                        options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                        documentAttributes: nil
                                                        error: nil
                                                       ] autorelease] ;
        //NSLog(@"item des %@ and attr %@",itemDescribtionStr,attributedString);
        
        UILabel * descriptionHeadLbl = [[[UILabel alloc]init]autorelease];
        [descriptionHeadLbl setTextColor:headercolor];
        [descriptionHeadLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [descriptionHeadLbl setTextAlignment:NSTextAlignmentLeft];
        [descriptionHeadLbl setText:[delegate.languageDict valueForKey:@"description"]];
        [descriptionHeadLbl setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 40)];
        [itemDescribtionView addSubview:descriptionHeadLbl];
        
        UITextView * itemDescriptionTextView = [[[UITextView alloc]init]autorelease];
        [itemDescriptionTextView setDataDetectorTypes:UIDataDetectorTypeLink];
        [itemDescriptionTextView setDelegate:self];
        [itemDescriptionTextView setUserInteractionEnabled:YES];
        [itemDescriptionTextView setScrollEnabled:NO];
        [itemDescriptionTextView setEditable:NO];
        [itemDescriptionTextView setFrame:CGRectMake(5,40,delegate.windowWidth-10,10)];
  
        
        [itemDescriptionTextView setAttributedText:attributedString];
        
//        [itemDescriptionTextView setFrame:CGRectMake(5,40,delegate.windowWidth-10,itemDescriptionTextView.intrinsicContentSize.height+10)];

        [itemDescriptionTextView setFont:[UIFont fontWithName:appFontRegular size:17]];
        
//        [itemDescriptionTextView sizeToFit];
    
        [itemDescriptionTextView layoutIfNeeded]; // <--- Add this


        CGSize sizeThatFitsTextView = [itemDescriptionTextView sizeThatFits:CGSizeMake(delegate.windowWidth-10, MAXFLOAT)];
        CGFloat txtViewHeight = sizeThatFitsTextView.height ;
        [itemDescriptionTextView setFrame:CGRectMake(5,40,delegate.windowWidth-10,txtViewHeight)];
        //NSLog(@"content size %f test size %f",itemDescriptionTextView.intrinsicContentSize.height,sizeThatFitsTextView.height);

        [itemDescribtionView addSubview:itemDescriptionTextView];
        

        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [descriptionHeadLbl setTextAlignment:NSTextAlignmentRight];
            [itemDescriptionTextView setTextAlignment:NSTextAlignmentRight];
        }
        UIView * firstlineView = [[[UIView alloc]init]autorelease];
        CGFloat height = itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height-30;

        
        if (height < 10){
            [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height,delegate.windowWidth,5)];
        }else{
            NSArray * filterArray = [self safeObjectInDetailPageArrayForKey:@"filters"];

            if ([filterArray count] == 0) {
                [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height,delegate.windowWidth,5)];
            }else{
                [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height,delegate.windowWidth,5)];

            }
        }
        [firstlineView setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:firstlineView];
        
        CGFloat width = delegate.windowWidth/3;
        UIImageView * viewIconImageView = [[[UIImageView alloc]init] autorelease];
        [viewIconImageView setImage:[UIImage imageNamed:@"view.png"]];
        [viewIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [viewIconImageView setFrame:CGRectMake(10,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,24,24)];
        [itemDescribtionView addSubview:viewIconImageView];
        
        UILabel * itemViewDetailsLabel = [[[UILabel alloc]init]autorelease];
        [itemViewDetailsLabel setTextColor:filterHeadercolor];
        [itemViewDetailsLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [itemViewDetailsLabel setTextAlignment:NSTextAlignmentLeft];          [itemViewDetailsLabel setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"views_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"views"]]];
        [itemViewDetailsLabel setFrame:CGRectMake(viewIconImageView.frame.origin.x+viewIconImageView.frame.size.width+5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-35,30)];
        [itemDescribtionView addSubview:itemViewDetailsLabel];
        
        UIView *likelineview = [[[UIView alloc] init] autorelease];
        [likelineview setFrame:CGRectMake(width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
        [likelineview setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:likelineview];
        
        UIImageView * favIconImageView = [[[UIImageView alloc]init] autorelease];
        [favIconImageView setImage:[UIImage imageNamed:@"like-count.png"]];
        [favIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [favIconImageView setFrame:CGRectMake(likelineview.frame.origin.x+likelineview.frame.size.width+10,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,24,24)];
        [itemDescribtionView addSubview:favIconImageView];
        
        likeCountLbl = [[[UILabel alloc]init]autorelease];
        [likeCountLbl setTextColor:filterHeadercolor];
        [likeCountLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [likeCountLbl setTextAlignment:NSTextAlignmentLeft];
        [itemDescribtionView addSubview:likeCountLbl];
        
        if([[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue]==0){
            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
        }else{
            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
        }
        [likeCountLbl setFrame:CGRectMake(favIconImageView.frame.origin.x+favIconImageView.frame.size.width+5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-40,30)];
        
        UIView *commentlineview = [[[UIView alloc] init] autorelease];
        [commentlineview setFrame:CGRectMake((width*2)-10,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
        [commentlineview setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:commentlineview];
        
        
        UIImageView * commentIconImageView = [[[UIImageView alloc]init] autorelease];
        [commentIconImageView setImage:[UIImage imageNamed:@"comment.png"]];
        [commentIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [commentIconImageView setFrame:CGRectMake(commentlineview.frame.origin.x+commentlineview.frame.size.width+10,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,34,34)];
        [itemDescribtionView addSubview:commentIconImageView];
        
        
        UILabel *  commentCountLbl= [[[UILabel alloc]init]autorelease];
        [commentCountLbl setTextColor:filterHeadercolor];
        delegate.commentCount =[[self safeObjectInDetailPageArrayForKey:@"comments_count"]intValue];
        [commentCountLbl setTag:1024];
        [commentCountLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [commentCountLbl setTextAlignment:NSTextAlignmentLeft];
        if([[self safeObjectInDetailPageArrayForKey:@"comments_count"] intValue]>1){
            [commentCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]]];
        }else{
            [commentCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]]];
        }
        [commentCountLbl setFrame:CGRectMake(commentIconImageView.frame.origin.x+commentIconImageView.frame.size.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        [itemDescribtionView addSubview:commentCountLbl];
        
        
        UIButton *commentButton = [[[UIButton alloc] init] autorelease];
        [commentButton addTarget:self action:@selector(commentButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [commentButton setFrame:CGRectMake(commentIconImageView.frame.origin.x+commentIconImageView.frame.size.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        [itemDescribtionView addSubview:commentButton];
        
        [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,commentCountLbl.frame.origin.y+commentCountLbl.frame.size.height+10)];
        
        //        [itemDescribtionView setFrame:CGRectMake(0,bannerMainView.frame.size.height+bannerMainView.frame.origin.y+5,delegate.windowWidth,commentCountLbl.frame.origin.y+commentCountLbl.frame.size.height+10)];

        if([delegate.languageSelected isEqualToString:@"Arabic"])
        {
            [commentCountLbl setTextAlignment:NSTextAlignmentRight];
            [likeCountLbl setTextAlignment:NSTextAlignmentRight];
            [itemViewDetailsLabel setTextAlignment:NSTextAlignmentRight];
            [viewIconImageView setFrame:CGRectMake(delegate.windowWidth-40,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,25,25)];
            [itemViewDetailsLabel setFrame:CGRectMake(viewIconImageView.frame.origin.x-5-itemViewDetailsLabel.intrinsicContentSize.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,itemViewDetailsLabel.intrinsicContentSize.width,30)];
            [likelineview setFrame:CGRectMake(width*2-15,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
            [favIconImageView setFrame:CGRectMake(likelineview.frame.origin.x+likelineview.frame.size.width-35,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,20,20)];
            [likeCountLbl setFrame:CGRectMake(favIconImageView.frame.origin.x-45-favIconImageView.intrinsicContentSize.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,likeCountLbl.intrinsicContentSize.width,25)];
            [commentlineview setFrame:CGRectMake(width-5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
            [commentIconImageView setFrame:CGRectMake(commentlineview.frame.origin.x+commentlineview.frame.size.width-40,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,30,30)];
            [commentCountLbl setFrame:CGRectMake(commentIconImageView.frame.origin.x-commentIconImageView.intrinsicContentSize.width-20,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,commentCountLbl.intrinsicContentSize.width,30)];
            [commentButton setFrame:CGRectMake(commentIconImageView.frame.origin.x-55,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        }
    }
    
    //addbanner
    
    {
        //        if ([[NSString stringWithFormat:@"%@", theApp.adsenseEnable] isEqualToString:@"enable"]) {
        //        if ([[NSString stringWithFormat:@"%@", adsensenable] isEqualToString:@"enable"]) {

        if(delegate.addSenseFlag) {


             //Banner view
        delegate.addSenseFlag = YES;
                    bannerMainView = [[[UIView alloc] init] autorelease];
                    [bannerMainView setBackgroundColor:[UIColor whiteColor]];
                    [mainPageScrollView addSubview:bannerMainView];
                    [bannerMainView setHidden:NO];
                    [bannerMainView setFrame:CGRectMake(10,itemDescribtionView.frame.size.height+itemDescribtionView.frame.origin.y+5,delegate.windowWidth-20,250)];
                    CGFloat width = delegate.windowWidth-20;
                    bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 250)];
            //                    NSString *admob = delegate.admobid;
            //                    NSLog(@"valuesssadmob:%@",admob);
            //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
            

            //                    self.bannerView1.adUnitID = @"ca-app-pub-5715282198267632/8221103660";
            
                    self.bannerView1.adUnitID = adsenseid;

                    bannerView1.rootViewController = self;
                    self.bannerView1.delegate = self;
                    [bannerMainView addSubview:bannerView1];
                    [bannerView1 loadRequest:[GADRequest request]];
            // }
        }
        else {
            
            //            [bannerMainView setFrame:CGRectMake(0,itemDescribtionView.frame.size.height+itemDescribtionView.frame.origin.y+5,delegate.windowWidth,0)];

            
            bannerMainView = [[[UIView alloc] init] autorelease];
            [bannerMainView setBackgroundColor:[UIColor whiteColor]];
            [mainPageScrollView addSubview:bannerMainView];
            [bannerMainView setHidden:NO];
            [bannerMainView setFrame:CGRectMake(0,itemDescribtionView.frame.size.height+itemDescribtionView.frame.origin.y+5,delegate.windowWidth,0)];
            CGFloat width = delegate.windowWidth;
            bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 0)];
            //            NSString *admob = delegate.admobid;
            //            NSLog(@"valuesssadmob:%@",admob);
            //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
            self.bannerView1.adUnitID = adsenseid;//adsenseKey;
            bannerView1.rootViewController = self;
            self.bannerView1.delegate = self;
            [bannerMainView addSubview:bannerView1];
            [bannerView1 loadRequest:[GADRequest request]];

        }
        
       
    }
    //LocationView
    
    {
        locationandUserView = [[[UIView alloc]init] autorelease];
        [locationandUserView setBackgroundColor:[UIColor whiteColor]];
        [mainPageScrollView addSubview:locationandUserView];
        
        
//        CLGeocoder *ceo = [[[CLGeocoder alloc]init] autorelease];
//        CLLocation *loc = [[CLLocation alloc]initWithLatitude:[[self safeObjectInDetailPageArrayForKey:@"latitude"]doubleValue] longitude:[[self safeObjectInDetailPageArrayForKey:@"longitude"]doubleValue]];
//        [ceo reverseGeocodeLocation: loc completionHandler:
//         ^(NSArray *placemarks, NSError *error) {
//             CLPlacemark *placemark = [placemarks objectAtIndex:0];
//             //String to hold address
//             NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@", "];
//             [locationnameArray removeAllObjects];
//             [locationnameArray addObject:[NSString stringWithFormat:@"%@",locatedAt]];
//         }];
        
        CLGeocoder *ceo = [[[CLGeocoder alloc] init] autorelease];
        CLLocation *loc = [[CLLocation alloc] initWithLatitude:[[self safeObjectInDetailPageArrayForKey:@"latitude"] doubleValue]
                                                     longitude:[[self safeObjectInDetailPageArrayForKey:@"longitude"] doubleValue]];
        [ceo reverseGeocodeLocation:loc completionHandler:^(NSArray *placemarks, NSError *error) {
            if (error) {
                //NSLog(@"Error reverse geocoding location: %@", error.localizedDescription);
                return;
            }
            
            if (placemarks.count > 0) {
                CLPlacemark *placemark = [placemarks objectAtIndex:0];
                // Build the address string
                NSMutableArray *addressParts = [NSMutableArray array];
                
                if (placemark.name) [addressParts addObject:placemark.name];
                if (placemark.locality) [addressParts addObject:placemark.locality];
                if (placemark.administrativeArea) [addressParts addObject:placemark.administrativeArea];
                if (placemark.country) [addressParts addObject:placemark.country];
                if (placemark.postalCode) [addressParts addObject:placemark.postalCode];
                
                NSString *locatedAt = [addressParts componentsJoinedByString:@", "];
                [locationnameArray removeAllObjects];
                [locationnameArray addObject:[NSString stringWithFormat:@"%@", locatedAt]];
                
                //NSLog(@"Address: %@", locatedAt);
            } else {
                //NSLog(@"No placemarks found");
            }
        }];

        
        
        UIImageView * locIconImageView = [[[UIImageView alloc]init] autorelease];
        [locIconImageView setImage:[UIImage imageNamed:@"location.png"]];
        [locIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [locIconImageView setFrame:CGRectMake(10,12,20,20)];
        [locationandUserView addSubview:locIconImageView];
        
        UILabel * itemLocationLabel = [[[UILabel alloc]init]autorelease];
        [itemLocationLabel setBackgroundColor:[UIColor whiteColor]];
        [itemLocationLabel setTextColor:headercolor];
        [itemLocationLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [itemLocationLabel setText:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"location"]]];
        [itemLocationLabel setTextAlignment:NSTextAlignmentLeft];
        [itemLocationLabel setFrame:CGRectMake(40,5,delegate.windowWidth-60,35)];
        [itemLocationLabel setBackgroundColor:clearcolor];
        [locationandUserView addSubview:itemLocationLabel];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [locIconImageView setFrame:CGRectMake(delegate.windowWidth-35,10,20,20)];
            [itemLocationLabel setTextAlignment:NSTextAlignmentRight];
            [itemLocationLabel setFrame:CGRectMake(10,5,delegate.windowWidth-50,35)];
            
        }
        
        
        float mapHeight = 150;
        UIImageView * locationImageView = [[[UIImageView alloc]init]autorelease];
        [locationImageView setFrame:CGRectMake(0,45,delegate.windowWidth,mapHeight)];
        [locationandUserView addSubview:locationImageView];
        [locationImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%f,%f&zoom=15&size=%.0fx%.0f&key=%@&sensor=false.jpg",mapURL,[[self safeObjectInDetailPageArrayForKey:@"latitude"]doubleValue],[[self safeObjectInDetailPageArrayForKey:@"longitude"]doubleValue],delegate.windowWidth,mapHeight,GOOGLE_API_KEY]]];
//        [locationImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%f,%f&zoom=15&size=%.0fx%.0f&key=%@&sensor=false.jpg",mapURL,[[self safeObjectInDetailPageArrayForKey:@"latitude"]doubleValue],[[self safeObjectInDetailPageArrayForKey:@"longitude"]doubleValue],delegate.windowWidth,mapHeight,delegate.googlemapkey]]];

        [locationImageView setContentMode:UIViewContentModeScaleAspectFill];
        locationImageView.layer.masksToBounds=YES;
        
        
        UIImageView * sellerImageView = [[[UIImageView alloc]init]autorelease];
        [sellerImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        [sellerImageView setContentMode:UIViewContentModeScaleAspectFill];
        sellerImageView.layer.masksToBounds=YES;
        sellerImageView.backgroundColor=whitecolor;
        [sellerImageView setUserInteractionEnabled:YES];
        [sellerImageView setTag:[[self safeObjectInDetailPageArrayForKey:@"seller_id"]intValue]];
        //        [sellerImageView setFrame:CGRectMake((delegate.windowWidth/2)-35,160,70,70)];
        [sellerImageView setFrame:CGRectMake(10,180,70,70)];
        
        [sellerImageView.layer setCornerRadius:35];
        [sellerImageView.layer masksToBounds];
        [sellerImageView setBackgroundColor:[UIColor clearColor]];
        //[sellerImageView.layer setBorderWidth:1.5];
        //[sellerImageView.layer setBorderColor:AppThemeColor.CGColor];
        
        UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergesterAction:)];
        [sellerImageView addGestureRecognizer:usergesture];
        [locationandUserView addSubview:sellerImageView];
        
        UIImageView * Verifiedsymbol = [[[UIImageView alloc]init]autorelease];
        //        [Verifiedsymbol setFrame:CGRectMake((delegate.windowWidth/2)+15,210,20,20)];
        [Verifiedsymbol setFrame:CGRectMake(65,220,15,15)];
        
        [Verifiedsymbol setBackgroundColor:[UIColor whiteColor]];
        [Verifiedsymbol.layer setBorderColor:[UIColor whiteColor].CGColor];
        dispatch_async(dispatch_get_main_queue(), ^{
            [Verifiedsymbol setImage:[UIImage imageNamed:@"tick-red.png"]];
        });
        
        [Verifiedsymbol.layer masksToBounds];
        [Verifiedsymbol.layer setCornerRadius:7];
        
        
        if([[self safeObjectInDetailPageArrayForKey:@"facebook_verification"] isEqualToString:@"true"] || [[self safeObjectInDetailPageArrayForKey:@"email_verification"] isEqualToString:@"true"] || [[self safeObjectInDetailPageArrayForKey:@"mobile_verification"] isEqualToString:@"true"]){
            // [locationandUserView addSubview:Verifiedsymbol];
        }
        
        UILabel * sellerNameLabel = [[[UILabel alloc]init]autorelease];
        [sellerNameLabel setText:[self safeObjectInDetailPageArrayForKey:@"seller_name"]];
        [sellerNameLabel setTextColor:AppTextColor];
        [sellerNameLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [sellerNameLabel setTextAlignment:NSTextAlignmentLeft];
        [locationandUserView addSubview:sellerNameLabel];
        
        UIImageView * mobileVerified = [[[UIImageView alloc]init]autorelease];
        if([[self safeObjectInDetailPageArrayForKey:@"mobile_verification"] isEqualToString:@"true"]){
            [mobileVerified setImage:[UIImage imageNamed:@"mob-veri.png"]];
        }else{
            [mobileVerified setImage:[UIImage imageNamed:@"mob-unveri.png"]];
        }
        [mobileVerified.layer setMasksToBounds:YES];
        [locationandUserView addSubview:mobileVerified];
        
        UIImageView * faceBookVerified = [[[UIImageView alloc]init]autorelease];
        if([[self safeObjectInDetailPageArrayForKey:@"facebook_verification"] isEqualToString:@"true"]){
            [faceBookVerified setImage:[UIImage imageNamed:@"fac-veri.png"]];
        }else{
            [faceBookVerified setImage:[UIImage imageNamed:@"fac-unveri.png"]];
        }
        [faceBookVerified.layer setMasksToBounds:YES];
        [locationandUserView addSubview:faceBookVerified];
        
        UIImageView * mailVerified = [[[UIImageView alloc]init]autorelease];
        if([[self safeObjectInDetailPageArrayForKey:@"email_verification"] isEqualToString:@"true"]){
            [mailVerified setImage:[UIImage imageNamed:@"mail-veri.png"]];
        }else{
            [mailVerified setImage:[UIImage imageNamed:@"mail-unveri.png"]];
        }
        [mailVerified.layer setMasksToBounds:YES];
        
        [sellerNameLabel setFrame:CGRectMake(100,200,delegate.windowWidth-100,25)];
        
        
        
        UIButton * callButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [callButton setBackgroundColor:AppThemeColor];
        [callButton setTitleColor:whitecolor forState:UIControlStateNormal];
        [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateNormal];
        [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateSelected];
        [callButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [callButton.layer setCornerRadius:3];
        [callButton.layer setMasksToBounds:YES];
        [callButton addTarget:self action:@selector(callButtonTapped) forControlEvents:UIControlEventTouchUpInside];
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
        {
            if ([[[self safeObjectInDetailPageArrayForKey:@"show_seller_mobile"]uppercaseString]isEqualToString:@"TRUE"])
            {
                [locationandUserView addSubview:callButton];
            }
        }
        
        [locationandUserView addSubview:mailVerified];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [mobileVerified setFrame:CGRectMake((delegate.windowWidth/2)+15,255,30,30)];
            [mailVerified setFrame:CGRectMake((delegate.windowWidth/2)-45,255,30,30)];
        }
        
        if(delegate.buynowModuleFlag)
        {
            TPFloatRatingView * ratingView = [[[TPFloatRatingView alloc]init] autorelease];
            ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
            ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
            ratingView.contentMode = UIViewContentModeScaleAspectFill;
            ratingView.maxRating = 5;
            ratingView.minRating = 0;
            if ([self.videoPage isEqualToString:@"false"]){
                ratingView.rating = [[self safeObjectInDetailPageArrayForKey:@"seller_rating"]floatValue];
            }
            ratingView.editable = NO;
            ratingView.halfRatings = YES;
            ratingView.floatRatings = YES;
            [locationandUserView addSubview:ratingView];
            
            
            UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
            if ([self.videoPage isEqualToString:@"false"]){
                NSString * rating_user_count = [NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"rating_user_count"]];
                if ([rating_user_count isEqualToString:@"Json Error"]){
                    [ratingCount setText:[NSString stringWithFormat:@"(0)"]];
                }else{
                    [ratingCount setText:[NSString stringWithFormat:@"(%@)",[self safeObjectInDetailPageArrayForKey:@"rating_user_count"]]];
                }
            }
            [ratingCount setFont:[UIFont fontWithName:appFontRegular size:15]];
            [ratingCount setTextAlignment:NSTextAlignmentLeft];
            [ratingCount setNumberOfLines:1];
            [ratingCount setTextColor:headercolor];
            [ratingCount setBackgroundColor:clearcolor];
            [locationandUserView addSubview:ratingCount];
            
            [ratingView setFrame:CGRectMake(100,225,80,15)];
            [ratingCount setFrame:CGRectMake(185,225,35,15)];
            
            [mobileVerified setFrame:CGRectMake(95,245,30,30)];
            [faceBookVerified setFrame:CGRectMake(130,245,30,30)];
            [mailVerified setFrame:CGRectMake(165,245,30,30)];
            [callButton setFrame:CGRectMake(delegate.windowWidth-80,232,70,30)];
            
            [locationandUserView setFrame:CGRectMake(0,bannerMainView.frame.size.height+bannerMainView.frame.origin.y+5,delegate.windowWidth,290)];
            
            
        }
        else
        {
            [mobileVerified setFrame:CGRectMake(95,225,30,30)];
            [faceBookVerified setFrame:CGRectMake(130,225,30,30)];
            [mailVerified setFrame:CGRectMake(165,225,30,30)];
            [callButton setFrame:CGRectMake(delegate.windowWidth-80,222,70,30)];
            
            [locationandUserView setFrame:CGRectMake(0,bannerMainView.frame.size.height+bannerMainView.frame.origin.y+5,delegate.windowWidth,270)];
            
        }
        
        
    }
    
    //More Products
    {
        
        moreItemsView = [[[UIView alloc]init] autorelease];
        [moreItemsView setBackgroundColor:clearcolor];
        [moreItemsView setFrame:CGRectMake(0,locationandUserView.frame.size.height+locationandUserView.frame.origin.y+5,delegate.windowWidth,290)];
        [mainPageScrollView addSubview:moreItemsView];
        
        UILabel * moreItemFromLabel = [[[UILabel alloc]init]autorelease];
        [moreItemFromLabel setTextColor:headercolor];
        [moreItemFromLabel setText:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"more_items_from"],[self safeObjectInDetailPageArrayForKey:@"seller_name"]]];
        [moreItemFromLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [moreItemFromLabel setFrame:CGRectMake(10,5,delegate.windowWidth-20,25)];
        [moreItemsView addSubview:moreItemFromLabel];
        
        
        _moreItemLoader.lineWidth = 2.0;
        _moreItemLoader.colorArray = [NSArray arrayWithObjects:headercolor, nil];
        [_moreItemLoader setFrame:CGRectMake(delegate.windowWidth/2-12,160-12,24,24)];
        [moreItemsView addSubview:_moreItemLoader];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [moreItemFromLabel setTextAlignment:NSTextAlignmentRight];
        }
        moreItemsgridView = [[OmniGridView alloc] init];
        moreItemsgridView.gridDelegate = self;
        moreItemsgridView.tag = 7000;
        [moreItemsgridView setBackgroundColor:BackGroundColor];
        [moreItemsgridView setFrame:CGRectMake(5,35,delegate.windowWidth-10,250)];
        [moreItemsgridView setBackgroundColor:BackGroundColor];
        [moreItemsView addSubview:moreItemsgridView];
        [moreItemsView bringSubviewToFront:_moreItemLoader];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [moreItemsgridView setTransform:CGAffineTransformMakeScale(-1, 1)];
        }

        
//        [mainPageScrollView setContentSize:CGSizeMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+70)];
    }
    //realted product
    {
        
        relatedItemsView = [[[UIView alloc]init] autorelease];
        [relatedItemsView setBackgroundColor:clearcolor];
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+5,delegate.windowWidth,290)];
        [mainPageScrollView addSubview:relatedItemsView];
        
        UILabel * relatedItemFromLabel = [[[UILabel alloc]init]autorelease];
        [relatedItemFromLabel setTextColor:headercolor];
        [relatedItemFromLabel setText:[delegate.languageDict objectForKey:@"related_products"]];
        [relatedItemFromLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [relatedItemFromLabel setFrame:CGRectMake(10,5,delegate.windowWidth-20,25)];
        [relatedItemsView addSubview:relatedItemFromLabel];
        
        _relatedItemLoader.lineWidth = 2.0;
        _relatedItemLoader.colorArray = [NSArray arrayWithObjects:headercolor, nil];
        [_relatedItemLoader setFrame:CGRectMake(delegate.windowWidth/2-12,160-12,24,24)];
        [relatedItemsView addSubview:_relatedItemLoader];
        
      
        relatedItemsgridView = [[OmniGridView alloc] init];
        relatedItemsgridView.gridDelegate = self;
        relatedItemsgridView.tag = 7001;
        [relatedItemsgridView setBackgroundColor:BackGroundColor];
        [relatedItemsgridView setFrame:CGRectMake(5,35,delegate.windowWidth-10,250)];
        [relatedItemsgridView setBackgroundColor:BackGroundColor];
        [relatedItemsView addSubview:relatedItemsgridView];
        [relatedItemsView bringSubviewToFront:_relatedItemLoader];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [relatedItemsgridView setTransform:CGAffineTransformMakeScale(-1, 1)];
            [relatedItemFromLabel setTextAlignment:NSTextAlignmentRight];

        }

        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+200)];
    }
    
    //Sticky Button View
    
    {
        if (is_iPhoneX) {
            buttonsView = [[[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-155,delegate.windowWidth, 80)] autorelease];
        }else{
            buttonsView = [[[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-120,delegate.windowWidth, 60)] autorelease];
        }
        UILabel *viewlabel = [[[UILabel alloc] init] autorelease];
        [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
        if (delegate.promotionModuleFlag)
        {
            [buttonsView setBackgroundColor:whitecolor];
            [viewlabel setBackgroundColor:BackGroundColor];
            [buttonsView addSubview:viewlabel];
        }
        else
        {
            [buttonsView setBackgroundColor:[UIColor whiteColor]];
            
        }
        buttonsView.layer.masksToBounds = NO;
        [self.view addSubview:buttonsView];
        [self.view bringSubviewToFront:buttonsView];
        
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]])
        {
            UIButton * promotBtnTapped = [UIButton buttonWithType:UIButtonTypeCustom];
            [promotBtnTapped setTintColor:[UIColor whiteColor]];
            [promotBtnTapped setTitleColor:whitecolor forState:UIControlStateNormal];
            [promotBtnTapped setTitleColor:whitecolor forState:UIControlStateSelected];
            [promotBtnTapped.titleLabel setFont:ButtonFont];
            promotBtnTapped.layer.cornerRadius = 3.0f;
            promotBtnTapped.clipsToBounds = true;
            
            UIButton * insightBtnTapped = [UIButton buttonWithType:UIButtonTypeCustom];
            [insightBtnTapped setTintColor:[UIColor whiteColor]];
            [insightBtnTapped setTitleColor:whitecolor forState:UIControlStateNormal];
            [insightBtnTapped setTitleColor:whitecolor forState:UIControlStateSelected];
            [insightBtnTapped.titleLabel setFont:ButtonFont];
            [insightBtnTapped setBackgroundColor:AppThemeColor];
            insightBtnTapped.layer.cornerRadius = 3.0f;
            insightBtnTapped.clipsToBounds = true;

            if (delegate.promotionModuleFlag)
            {
                [promotBtnTapped setFrame:CGRectMake(delegate.windowWidth/2, 10, delegate.windowWidth/2, 40)];
                [buttonsView addSubview:promotBtnTapped];
                [mainPageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+50)];
                if (is_iPhoneX) {
                    [insightBtnTapped setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
                    [promotBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }else{
                    [promotBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                    [insightBtnTapped setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }
                [insightBtnTapped setTitleColor:AppThemeColor forState:UIControlStateNormal];
                insightBtnTapped.layer.borderWidth = 1.0f;
                [insightBtnTapped setBackgroundColor:whitecolor];
                [insightBtnTapped.layer setBorderColor:AppThemeColor.CGColor];
            }else{
                [insightBtnTapped setFrame:CGRectMake(10,0,(delegate.windowWidth-20),40)];
            }
            
            [insightBtnTapped setTitle:[delegate.languageDict objectForKey:@"insights"] forState:UIControlStateNormal];
            [insightBtnTapped addTarget:self action:@selector(redirectToInsightsPage) forControlEvents:UIControlEventTouchUpInside];
            [buttonsView addSubview:insightBtnTapped];

            [promotBtnTapped setBackgroundColor:AppThemeColor];
            
            if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
                if(![[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"promotion_type"]] isEqualToString:@"Normal"]){
                    [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"Promotion Details"] forState:UIControlStateNormal];
                    [promotBtnTapped addTarget:self action:@selector(redirectToPromoDetailPage) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"promote_your_product"] forState:UIControlStateNormal];
                    [promotBtnTapped addTarget:self action:@selector(redirectToPromoPage) forControlEvents:UIControlEventTouchUpInside];
                }
            }else{
                [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"back_to_sale"] forState:UIControlStateNormal];
                [promotBtnTapped addTarget:self action:@selector(backToSale) forControlEvents:UIControlEventTouchUpInside];
            }
        }
        else
        {
            UIButton * ContactButton = [UIButton buttonWithType:UIButtonTypeCustom];
            [ContactButton setBackgroundColor:AppThemeColor];
            [ContactButton setTitle:[delegate.languageDict objectForKey:@"chat"] forState:UIControlStateNormal];
            [ContactButton.titleLabel setFont:[UIFont fontWithName:appFontBold size:17]];
            [ContactButton.layer setBorderWidth:1];
            [ContactButton.layer setBorderColor:AppThemeColor.CGColor];
            [ContactButton setTintColor:whitecolor];
            [ContactButton.layer setCornerRadius:3];
            [ContactButton.layer setMasksToBounds:YES];
            if (is_iPhoneX) {
                [ContactButton setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
            }else{
                [ContactButton setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
            }
            [ContactButton addTarget:self action:@selector(contactSellerPopup) forControlEvents:UIControlEventTouchUpInside];
            [buttonsView addSubview:ContactButton];
            if(delegate.buynowModuleFlag)
            {
                UIButton * buynowBtn = [UIButton buttonWithType:UIButtonTypeCustom];
                [buynowBtn setBackgroundColor:AppThemeColor];
                [buynowBtn setTitle:[delegate.languageDict objectForKey:@"buynow"] forState:UIControlStateNormal];
                [buynowBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:17]];
                [buynowBtn.layer setCornerRadius:3];
                [buynowBtn.layer setMasksToBounds:YES];
                if (is_iPhoneX) {
                    [buynowBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }else{
                    [buynowBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }
                [buynowBtn addTarget:self action:@selector(redirectBuynow) forControlEvents:UIControlEventTouchUpInside];
//                NSLog(@"[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
                if ([[[self safeObjectInDetailPageArrayForKey:@"instant_buy"]uppercaseString]isEqualToString:@"1"] &&  [[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"])
                {
                    [ContactButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
                    [ContactButton setBackgroundColor:whitecolor];
                    [ContactButton.layer setBorderColor:AppThemeColor.CGColor];
                    [buttonsView addSubview:buynowBtn];
                }
                else
                {
                    if (is_iPhoneX) {
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                    }else{
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                    }
                }
            }else{
                UIButton * makeOfferBtn = [UIButton buttonWithType:UIButtonTypeCustom];
                [makeOfferBtn setBackgroundColor:AppThemeColor];
                [makeOfferBtn setTitle:[delegate.languageDict objectForKey:@"make_an_offer"] forState:UIControlStateNormal];
                [makeOfferBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:17]];
                [makeOfferBtn.layer setCornerRadius:3];
                [makeOfferBtn.layer setMasksToBounds:YES];
                if (is_iPhoneX) {
                    [makeOfferBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }else{
                    [makeOfferBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                }
                [makeOfferBtn addTarget:self action:@selector(makeAnOfferPopup) forControlEvents:UIControlEventTouchUpInside];
                if ([[[self safeObjectInDetailPageArrayForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"])
                {
                    [ContactButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
                    [ContactButton setBackgroundColor:whitecolor];
                    [ContactButton.layer setBorderColor:AppThemeColor.CGColor];
                    [buttonsView addSubview:makeOfferBtn];
                }
                else
                {
                    if (is_iPhoneX) {
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                    }else{
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                    }
                    
                }
            }
        }
    }
    //Load Seller Products
    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[self safeObjectInDetailPageArrayForKey:@"seller_id"]]&&[[self safeObjectInDetailPageArrayForKey:@"item_approve"]intValue]==0)
    {
        if (!callSimilarDataFunction) {
            [self performSelectorOnMainThread:@selector(loadingsimalarPageData) withObject:nil waitUntilDone:YES];

        }else{
            [_moreItemLoader stopAnimation];
            [_relatedItemLoader stopAnimation];
        }
    }
    if ([moreItemsArray count] != 0) {
        [_moreItemLoader stopAnimation];
    }
    [self showOrHideMoreFunction];
    [self showOrHideRelatedItems];
}
#pragma mark - Convert HTML to string format

-(NSString *)convertHTML:(NSString *)html
{
    NSScanner *myScanner;
    NSString *text = nil;
    myScanner = [NSScanner scannerWithString:html];
    while ([myScanner isAtEnd] == NO) {
        [myScanner scanUpToString:@"<" intoString:NULL] ;
        [myScanner scanUpToString:@">" intoString:&text] ;
        html = [html stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%@>", text] withString:@" "];
    }
    html = [html stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    //    NSString *decodedString = [html stringByDecodingHTMLEntities];
    return [self replaceHTMLEntitiesInString:html];
    
}
- (NSString *) replaceHTMLEntitiesInString:(NSString *) htmlString {
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@"\n"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&quot;" withString:@"\""];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&lt;" withString:@"<"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&gt;" withString:@">"];
    
    NSString *decodedString = [htmlString stringByDecodingHTMLEntities];
    
    return decodedString;
}


#pragma mark - View Item image
-(void)imagegesterAction:(UITapGestureRecognizer *) sender
{
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[self safeObjectInDetailPageArrayForKey:@"photos"]];
    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:[[array objectAtIndex:0]valueForKey:@"item_url_main_original"]]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = NO;
    browser.displayDoneButton = YES;
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}

#pragma mark  IDMPhotoBrowser Delegate

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didShowPhotoAtIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    NSLog(@"Did didShowPhotoAtIndex photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser willDismissAtPageIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    NSLog(@"Did willDismissAtPageIndex photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didDismissAtPageIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    NSLog(@"Did dismiss photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didDismissActionSheetWithButtonIndex:(NSUInteger)buttonIndex photoIndex:(NSUInteger)photoIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:photoIndex];
    NSLog(@"Did dismiss actionSheet with photo index: %zu, photo caption: %@", photoIndex, photo.caption);
    
    NSString *title = [NSString stringWithFormat:@"Option %zu", buttonIndex+1];
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:title
                                 message:nil
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];

   
}
-(void)playYoutubeVideo{
    [self performSelectorOnMainThread:@selector(centerLoadig) withObject:nil waitUntilDone:YES];

    NSString * youtube_link = [self safeObjectInDetailPageArrayForKey:@"youtube_link"];
    _playerView.frame = CGRectMake(0, 0, delegate.windowWidth, 200);
    //NSLog(@"Youtube link %@ \n vidoe id %@",youtube_link,[NSString stringWithFormat:@"%@",[self extractYoutubeIdFromLink:youtube_link]]);
    NSDictionary *playerVars = @{@"playsinline" : @1,@"origin" : @"https://youtu.be"};
    [_playerView loadWithVideoId:[NSString stringWithFormat:@"%@",[self extractYoutubeIdFromLink:youtube_link]] playerVars:playerVars];
    _playerView.delegate = self;
    [self.view addSubview:_playerView];
  

}
- (NSString *)extractYoutubeIdFromLink:(NSString *)link {
    NSString *regexString = @"((?<=(v|V)/)|(?<=be/)|(?<=(\\?|\\&)v=)|(?<=embed/))([\\w-]++)";
    NSRegularExpression *regExp = [NSRegularExpression regularExpressionWithPattern:regexString
                                                                            options:NSRegularExpressionCaseInsensitive
                                                                              error:nil];
    
    NSArray *array = [regExp matchesInString:link options:0 range:NSMakeRange(0,link.length)];
    if (array.count > 0) {
        NSTextCheckingResult *result = array.firstObject;
        return [link substringWithRange:result.range];
    }
    return nil;
}
#pragma youtube player delegate
- (void)playerViewDidBecomeReady:(WKYTPlayerView *)playerView{
    //NSLog(@"reay play video");
    [_playerView playVideo];
}
- (void)playerView:(WKYTPlayerView *)playerView receivedError:(WKYTPlayerError)error{
    [self stopLoading];
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:[delegate.languageDict objectForKey:@"somethingwrong"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
}
- (void)playerView:(WKYTPlayerView *)playerView didChangeToState:(WKYTPlayerState)state {
    //NSLog(@"state %ld",(long)state);
    switch (state) {
        case kWKYTPlayerStatePlaying:
            //NSLog(@"Started playback");
            [self stopLoading];
            _playerView.hidden = false;
            break;
        case kWKYTPlayerStatePaused:
            [self stopLoading];
            [UIApplication sharedApplication].statusBarHidden = NO;
            _playerView.hidden = true;
            break;
        default:
            break;
    }
}

-(void)callButtonTapped
{

    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL)
    {
        if ([[UIDevice currentDevice].model isEqualToString:@"iPhone"])
        {
            if (itemEnableFlag)
            {
                NSString *mobileNo = [[self safeObjectInDetailPageArrayForKey:@"mobile_no"] stringByReplacingOccurrencesOfString:@" " withString:@""];
                NSString *phoneNumber = [@"telprompt://+" stringByAppendingString:mobileNo];

                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:phoneNumber] options:@{} completionHandler:nil];
            }
            else
            {
                [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
            }
            
            
        }
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
    
    
    
}



#pragma mark - Make offer popup

- (IBAction)closeMakeOffPopupButton:(id)sender {
    [self.view endEditing:YES];
    makeAnOfferBG.hidden = YES;
    MoreViewPopup.hidden = YES;
    [buttonsView setHidden:NO];
}

#pragma mark  Make offer Numberkeypad
-(void)doneWithNumberPad{
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    
    [self.view endEditing:YES];
}

-(void)makeAnOfferPopup
{
    
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag)
        {
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontBold size:16]];
            [MoreViewPopup setHidden:YES];
            [buttonsView setHidden:YES];
           // [typeYourOfferTxtView setKeyboardType:UIKeyboardTypeDecimalPad];
            
            [makeAnOfferBG setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
            [makeAnOffUserImageView.layer setCornerRadius:35];
            [makeAnOfferBG setHidden:NO];
            makeAnOfferBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
            [self.view bringSubviewToFront:makeAnOfferBG];
            
            
            makeAnOffUserImageView.layer.borderWidth = 2;
            makeAnOffUserImageView.layer.borderColor = [UIColor whiteColor].CGColor;
            [makeAnOffUserImageView.layer setMasksToBounds:YES];
            [makeAnOffUserImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            
            [makeANOfferUserNameLabel setTextColor:AppTextColor];
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [makeANOfferUserNameLabel setTextAlignment:NSTextAlignmentCenter];
            [makeANOfferUserNameLabel setText:[self safeObjectInDetailPageArrayForKey:@"seller_name"]];
            [makeAnOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            [typeYourOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            [lblPlaceholder setFont:[UIFont fontWithName:appFontRegular size:16]];

        }
        else
        {
            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

- (IBAction)makeOfferSendButton:(id)sender
{
    [self.view endEditing:YES];
    NSString *trimmedString = [makeAnOfferTxtView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([typeYourOfferTxtView.text isEqualToString:@""] && [makeAnOfferTxtView.text isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Should not be Empty, Please Enter some text"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

    }
    else if ([typeYourOfferTxtView.text isEqualToString:[delegate.languageDict objectForKey:@"type_your_offer"]] || [typeYourOfferTxtView.text  isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please fill all fields"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

    }
    else if ([makeAnOfferTxtView.text isEqualToString:[delegate.languageDict objectForKey:@"type_your_message"]] || [trimmedString isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please fill all fields"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

    }else if([typeYourOfferTxtView.text intValue]>=[[self safeObjectInDetailPageArrayForKey:@"price"] intValue]){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Offer price should less than product price"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

      
    }else if([makeAnOfferTxtView.text length]>500){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Maximum 500 Character only allowed"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
  
    }
    else if([typeYourOfferTxtView.text intValue]<=0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"entervalidprice"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
  
    }
    else
    {
        [makeoffersendBtn setEnabled:NO];
        if (trimmedString.length != 0)
        {
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
            [self getChatIdValue];
        }
    }
    [self.view endEditing:YES];
}
-(void) sendChatAfterId
{
    //    UITextView * textView = (UITextView*)[self.view viewWithTag:999];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    NSDate * currentDate = [NSDate date];
    [messagedict setObject:makeAnOfferTxtView.text forKey:@"message"];
    [messagedict setObject:[NSString stringWithFormat:@"%@/%@",userURL,[self safeObjectInDetailPageArrayForKey:@"seller_img"]] forKey:@"userImage"];
    [messagedict setObject:[self safeObjectInDetailPageArrayForKey:@"seller_name"] forKey:@"userName"];
    [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];
    [dict setObject:messagedict forKey:@"message"];
    [dict setObject:@"demo" forKey:@"receiverId"];
    [dict setObject:[self safeObjectInDetailPageArrayForKey:@"seller_name"] forKey:@"senderId"];
    //[socketIO sendEvent:@"message" withData:dict];
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Sendofferreq",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&source_id=%@&chat_id=%@&created_date=%@&message=%@&offer_price=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"id"],chatIDValue,[NSString stringWithFormat:@"%ld",unixTime],makeAnOfferTxtView.text,typeYourOfferTxtView.text];
    
    NSLog(@"SendOffURL: %@", url);
    NSLog(@"SendOffPARAMS: %@", userUpdate);
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    makeAnOfferBG.hidden = YES;
                    MoreViewPopup.hidden = YES;
                    [buttonsView setHidden:NO];
                    [lblPlaceholder setHidden:NO];
                    typeYourOfferTxtView.text = @"";
                    makeAnOfferTxtView.text = @"";
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                 message:[delegate.languageDict objectForKey:@"message_send_successfully"]
                                                 preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction* yesButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action) {
                                                }];
                    [alert addAction:yesButton];
                    [self presentViewController:alert animated:YES completion:nil];
             
                    [makeoffersendBtn setEnabled:true];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            else
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                 message:[delegate.languageDict objectForKey:@"somethingwrong"]
                                                 preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction* yesButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action) {
                                                }];
                    [alert addAction:yesButton];
                    [self presentViewController:alert animated:YES completion:nil];
           
                    [makeoffersendBtn setEnabled:true];
                    typeYourOfferTxtView.text = @"";
                    makeAnOfferTxtView.text = @"";
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    
                });
            }
        }
    }];
    [dataTask resume];
}

#pragma mark - Loading Progresswheel Initialize (makeOffer send & Buynow)

-(void) loadingIndicator{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 2.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:headercolor, nil];
    [_multiColorLoader setFrame:CGRectMake(10, 10, 15, 15)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [makeoffersendBtn addSubview:_multiColorLoader];
}
-(void) centerLoadig{
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight/2)-15, 30, 30)];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    [makeOffbgBtn setEnabled:NO];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
{
    [_multiColorLoader setFrame:CGRectMake(10, 10, 15, 15)];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    [makeOffbgBtn setEnabled:NO];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [makeOffbgBtn setEnabled:YES];
    [self.view setUserInteractionEnabled:YES];
}


-(void) loadingbuynowIndicator
{
    _buyNowmultiColorLoader=[[BLMultiColorLoader alloc]init];
    _buyNowmultiColorLoader.lineWidth = 4.0;
    _buyNowmultiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_buyNowmultiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-7.5, (delegate.windowHeight/2)-15, 30, 30)];
    [_buyNowmultiColorLoader startAnimation];
    [_buyNowmultiColorLoader setHidden:YES];
    [_buyNowmultiColorLoader stopAnimation];
    [self.view addSubview:_buyNowmultiColorLoader];
}

-(void) startBuynowLoading
{
    [_buyNowmultiColorLoader setHidden:NO];
    [_buyNowmultiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopBuynowLoading
{
    [_buyNowmultiColorLoader setHidden:YES];
    [_buyNowmultiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark  Parsing Function for chat id make offer

-(void) getChatIdValue
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"seller_id"]];
    
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    chatIDValue = [responseDictionary objectForKey:@"chat_id"];
                    [self sendChatAfterId];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma mark - redirect to Other class
#pragma mark  Comment Perfomance

-(void) commentButtonTapped:(id) sender
{

    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        reloadFlag = YES;
        CommentPage * commentPagePageObj = [[CommentPage alloc]initWithNibName:@"CommentPage" bundle:nil];
        [commentPagePageObj loadingComment:[self safeObjectInDetailPageArrayForKey:@"id"]];
        
        [self.navigationController pushViewController:commentPagePageObj animated:NO];
        [commentPagePageObj release];
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

#pragma mark Edit product

-(void)editButtonTapped:(id)sender
{

    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        delegate.editFlag = YES;
        [delegate.removedItemArray removeAllObjects];
        AddProductDetails * addproductPageDetailsObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
        [self.navigationController pushViewController:addproductPageDetailsObj animated:YES];
        [addproductPageDetailsObj release];
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

#pragma mark  redirect to profile

-(void)usergesterAction:(UITapGestureRecognizer *) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] intValue]==0){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
  
        
    }else{
        reloadFlag = NO;
        
//        UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init] ;
        [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];

        [self.navigationController pushViewController:newprofilePageObj animated:NO];
        [newprofilePageObj release];
    }
}

#pragma mark  redirect to messagedetailpage for chat with seller

-(void)contactSellerPopup
{

    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        [self closePopup];
        [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_id"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_name"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_img"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"item"]];
        [delegate.receiverdataArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"id"]]];
        if ([[self safeObjectInDetailPageArrayForKey:@"photos"] count]==0){
            [delegate.receiverdataArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:detailSelectedIndex]objectForKey:@"stream_thumbnail"]]];
        }else{
            [delegate.receiverdataArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@",[[[self safeObjectInDetailPageArrayForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]];
        }
        
        [delegate.receiverdataArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]]];
        [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"seller_name"]]];
        
        delegate.sendAboutMessage = YES;
        MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
        [messageDetailPageObj getChatId:delegate.receiverdataArray index:0 pageFrom:@"item"];
        if ([[self safeObjectInDetailPageArrayForKey:@"photos"] count]==0){
            messageDetailPageObj.type = @"video";
        }else{
            messageDetailPageObj.type = @"items";
        }
        [self.navigationController pushViewController:messageDetailPageObj animated:YES];
        [messageDetailPageObj release];
        
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}


#pragma  mark  redirect to CreateExchange

-(void) swapButtonTapped
{

    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    reloadFlag = NO;
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag) {
            CreateExchangePage * createExchangePageObj = [[CreateExchangePage alloc]initWithNibName:@"CreateExchangePage" bundle:nil];
            [createExchangePageObj getExchangePageDate:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
            [self.navigationController pushViewController:createExchangePageObj animated:YES];
            [createExchangePageObj release];
            
        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

#pragma  mark  redirect To PromotionPage (User promoted product detail)

-(void) redirectToPromoPage
{
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:[self safeObjectInDetailPageArrayForKey:@"id"]];
    [productDetailArray addObject:[delegate attributestringtostring:[self safeObjectInDetailPageArrayForKey:@"item_title"]]];
    if([[self safeObjectInDetailPageArrayForKey:@"photos"] count]==0){
        [productDetailArray addObject:@""];
    }else{
        [productDetailArray addObject:[[[self safeObjectInDetailPageArrayForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]];
    }
    
//    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    
    
    createPromotion * pageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [pageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}
#pragma  mark  buynow (dataparsing)

-(void) redirectBuynow
{
    
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if(buyNowFlag){
            if (itemEnableFlag)
            {
                buyNowFlag = NO; //disable
                [self performSelectorOnMainThread:@selector(startBuynowLoading) withObject:nil waitUntilDone:YES];
//                NSLog(@"[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
                
                [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[self safeObjectInDetailPageArrayForKey:@"id"]];
            }
            else
            {
                [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
            }
        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        [pageObj release];

        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}
-(void) apigetShippingAddress:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id
{
    delegate.offerPayment = NO;
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getShippingAddress",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,user_id,item_id];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if(!buyNowFlag)
            {
                buyNowFlag=YES;
                NSMutableDictionary * buynowDict = [[NSMutableDictionary alloc]init];
                [buynowDict setObject:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] forKey:@"item"];
                [buynowDict setObject:@"" forKey:@"address"];
                [delegate.buynowArray removeAllObjects];
                [delegate.buynowArray addObject:buynowDict];
                [buynowDict release];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                       
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        NSMutableDictionary * buynowDict = [[NSMutableDictionary alloc]init];
                        [buynowDict setObject:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] forKey:@"item"];
                        [buynowDict setObject:[[responseDictionary objectForKey:@"result"] objectAtIndex:0] forKey:@"address"];
                        [delegate.buynowArray removeAllObjects];
                        [delegate.buynowArray addObject:buynowDict];
                        [buynowDict release];
                        [self redirecttoaddShipping];
                        
                    });
                //}
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else{
                    dispatch_async(dispatch_get_main_queue(), ^{
                        buyNowFlag=YES;
                        
                        [self redirecttoaddShipping];
                    });
                }
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark  redirect To buynow (shipping/addshipping)

-(void) redirecttoSelectShipping
{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        
//        selectShipping * ShowAddressPageObj = [[selectShipping alloc]init];
//                [self.navigationController pushViewController:ShowAddressPageObj animated:YES];
//                [ShowAddressPageObj release];
        dispatch_async(dispatch_get_main_queue(), ^{
         CheckoutPage * checkoutPageObj = [[CheckoutPage alloc]init];
            checkoutPageObj.data = @"true";
           
        [self.navigationController pushViewController:checkoutPageObj animated:YES];
        [checkoutPageObj release];
        });
        
    }
}
-(void) redirecttoaddShipping
{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
//        AddressScrollPage * addeditAddressObj = [[AddressScrollPage alloc]init];
//
//            //    addeditAddressObj.isFirst = true;
//              //  NSMutableArray * newaddress = [[NSMutableArray alloc] init];
//               // [addeditAddressObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
//                [self.navigationController pushViewController:addeditAddressObj animated:YES];
//                [addeditAddressObj release];
        
        dispatch_async(dispatch_get_main_queue(), ^{
         CheckoutPage * checkoutPageObj = [[CheckoutPage alloc]init];
            checkoutPageObj.data = @"true";
        [self.navigationController pushViewController:checkoutPageObj animated:YES];
        [checkoutPageObj release];
        });
    }
}
#pragma  mark  redirect To PromotionPage (Promote own product)

-(void) redirectToPromoDetailPage
{
    PromotionDetail * pageObj = [[PromotionDetail alloc]initWithNibName:@"PromotionDetail" bundle:nil];
    [pageObj loadPromoteValues:[self safeObjectInDetailPageArrayForKey:@"id"]];
    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}

#pragma  mark  redirect To Insights (view details)

-(void) redirectToInsightsPage
{
    InsightsPage * pageObj = [[InsightsPage alloc]initWithNibName:@"InsightsPage" bundle:nil];
    pageObj.item_id = [self safeObjectInDetailPageArrayForKey:@"id"];
    pageObj.promoted = insightPromotion;

    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}


#pragma  mark - Again sell sold out products

-(void) backToSale
{
    [self closePopup];
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&value=0&item_id=%@",restAuth,[self safeObjectInDetailPageArrayForKey:@"id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    //NSLog(@"the url for back to sale %@",url);
    //NSLog(@"the params for back to sale %@",userUpdate);
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        //NSLog(@"the response for back to sale %@",data);
        //NSLog(@"the response for back to sale %@",response);

        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                        NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:[self safeMutableDictionaryForDetailPageArray]];
                        [mutableDict setObject:@"sold" forKey:@"item_status"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];

                    }else{
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                        NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:[self safeMutableDictionaryForDetailPageArray]];
                        [mutableDict setObject:@"onsale" forKey:@"item_status"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];

                        [mutableDict setObject:@"Normal" forKey:@"promotion_type"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];

                    }
                    [self settingSubViewsToMainView];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark  Mark product as sold and end promotion

-(void) markAsSold
{
    [self closePopup];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&value=1&item_id=%@",restAuth,[self safeObjectInDetailPageArrayForKey:@"id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if([[NSString stringWithFormat:@"%@",[self safeObjectInDetailPageArrayForKey:@"item_status"]] isEqualToString:@"onsale"]){
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                        NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:[self safeMutableDictionaryForDetailPageArray]];
                        [mutableDict setObject:@"sold" forKey:@"item_status"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];

                    }else{
                        NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:[self safeMutableDictionaryForDetailPageArray]];
                        [mutableDict setObject:@"onsale" forKey:@"item_status"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];
                        [mutableDict setObject:@"Normal" forKey:@"promotion_type"];
                        [delegate.detailPageArray replaceObjectAtIndex:delegate.detailArraySelectedIndex withObject:mutableDict];

//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                    }
                    [self settingSubViewsToMainView];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark  Delete own products

-(void) deleteProduct
{
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:[delegate.languageDict objectForKey:@"Do you want to surely delete this product?"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                                    NSString *urlString = [NSString stringWithFormat:@"%@deleteproduct",restSiteURL];
                                    NSURL *url = [NSURL URLWithString:urlString];
                                    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"id"]];
                                    
                                    //create the Method "GET" or "POST"
                                    [urlRequest setHTTPMethod:@"POST"];
                                    [urlRequest setURL:url];
                                    //Convert the String to Data
                                    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        //NSLog(@"Delete_url: %@",url);
        //NSLog(@"Delete_params: %@",userUpdate);
                                    //Apply the data to the body
                                    [urlRequest setHTTPBody:data1];
                                    
                                    NSURLSession *session = [NSURLSession sharedSession];
                                    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                                        if(data!=nil){
                                            NSError *parseError = nil;
                                            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                            //NSLog(@"Delete_response: %@",responseDictionary);
                                            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                                            {
                                                dispatch_async(dispatch_get_main_queue(), ^{
                                                    if([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]){
                                                        delegate.deleteProduct=@"YES";
                                                    }
                                                    
                                                    UIAlertController * alert = [UIAlertController
                                                                                 alertControllerWithTitle:nil
                                                                                 message:[delegate.languageDict objectForKey:@"product_deleted_duccessfully"]
                                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                                    UIAlertAction* yesButton = [UIAlertAction
                                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                                style:UIAlertActionStyleDefault
                                                                                handler:^(UIAlertAction * action) {
                                                                                    //for ok
                                                                                    [self.tabBarController.tabBar setHidden:NO];
                                                                                    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
                                                                                    [self.navigationController popViewControllerAnimated:YES];
                                                                                }];
                                     
                                                    [alert addAction:yesButton];
                                                    [self presentViewController:alert animated:YES completion:nil];
                                                   
                                                   
                                                });
                                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                                [HSUtility adminDisable];
                                            }
                                        }
                                    }];
                                    [dataTask resume];
                                }];
    [alert addAction:yesButton];
    UIAlertAction* noButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    

    [self closePopup];
}

#pragma  mark - Update product Views

-(void) increaseViewCount
{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@updateview",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL){
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@",restAuth,[self safeObjectInDetailPageArrayForKey:@"id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }else{
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=",restAuth,[self safeObjectInDetailPageArrayForKey:@"id"]];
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
        if(data!=nil){
            NSError *parseError = nil;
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


#pragma  mark - Scroll Delegate

-(void) scrollViewDidScroll:(UIScrollView *)scrollView
{
    if (scrollView.tag==1212)
    {
        if ([self.videoPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                int page;
                CGFloat pageWidth = scrollView.frame.size.width;
                page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
                if(page >= [StreamPlayImageArray count] || page < 0 || page == pagenumber) {
                    return;
                }
                pagenumber = page;
                galleryCountLbl.text = [NSString stringWithFormat:@"%d/%lu",pagenumber+1,[StreamPlayImageArray count]];
            }
        }else if ([self.itemPage isEqualToString:@"true"]){
            if ([[self safeObjectInDetailPageArrayForKey:@"photos"]count]!=0){
                int page;
                CGFloat pageWidth = scrollView.frame.size.width;
                page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
                if(page >= [StreamPlayImageArray count] || page < 0 || page == pagenumber) {
                    return;
                }
                pagenumber = page;
                galleryCountLbl.text = [NSString stringWithFormat:@"%d/%lu",pagenumber+1,[StreamPlayImageArray count]];
            }
        }
        else{
            int page;
            CGFloat pageWidth = scrollView.frame.size.width;
            page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
            if(page >= [[self safeObjectInDetailPageArrayForKey:@"photos"]count] || page < 0 || page == pagenumber) {
                return;
            }
            pagenumber = page;
            galleryCountLbl.text = [NSString stringWithFormat:@"%d/%lu",pagenumber+1,[[self safeObjectInDetailPageArrayForKey:@"photos"]count]];
        }
    }
    float titleYpos = ItemTitleView.frame.origin.y + 30;
    if (scrollView.contentOffset.y>titleYpos) {
        itemNameLabel.hidden = false;
    }else{
        itemNameLabel.hidden = true;
    }
}
#pragma mark  if no more items found reduce scroll size
-(void) showOrHideMoreFunction
{
    if ([moreItemsArray count]==0)
    {
        [moreItemsView setFrame:CGRectMake(0,locationandUserView.frame.size.height+locationandUserView.frame.origin.y+5,delegate.windowWidth,0)];
        [moreItemsView setHidden:YES];
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+10,200,25)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsgridView.frame.size.height+relatedItemsgridView.frame.origin.y+200)];
    }
    else
    {
        [moreItemsView setHidden:NO];
        [moreItemsView setFrame:CGRectMake(0,locationandUserView.frame.size.height+locationandUserView.frame.origin.y+5,delegate.windowWidth,300)];
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+40,200,25)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsgridView.frame.size.height+relatedItemsgridView.frame.origin.y+200)];
    }
    [self performSelectorOnMainThread:@selector(getRelatedProduct) withObject:nil waitUntilDone:YES];

}

-(void)showOrHideRelatedItems{
    if ([relatedItemsArray count]==0)
    {
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+5,delegate.windowWidth,0)];
        [relatedItemsView setHidden:YES];
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+10,200,25)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+200)];
    }
    else
    {
        [relatedItemsView setHidden:NO];
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+5,delegate.windowWidth,320)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+200)];
    }
}
#pragma mark - ParsingFunction

-(void) loadingsimalarPageData
{
    @try
    {
        callSimilarDataFunction = YES;
        if ([self.videoPage isEqualToString:@"true"]){
            [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:@"" item_id:self.product_Id seller_id:self.seller_Id sorting_id:@"" offset:@"0" limit:@"20" lat:@"9.925201" lon:@"78.119775" posted_within:@"100"distance:@"" distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode]];
        }else{
            [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:@"" item_id:[self safeObjectInDetailPageArrayForKey:@"id"] seller_id:[self safeObjectInDetailPageArrayForKey:@"seller_id"] sorting_id:@"" offset:@"0" limit:@"20" lat:@"9.925201" lon:@"78.119775" posted_within:@"100"distance:@"" distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode]];
        }
    }
    @catch (NSException * e) {
        //NSLog(@"Exception: %@", e);
    }
}
-(void) searchbyitemapiCallingFunction: (NSString*)api_username api_password:(NSString*)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,user_id,item_id];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    //NSLog(@"SearchByItem_Url:%@",url);
    //NSLog(@"SearchByItem_Params:%@",userUpdate);
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData* data, NSURLResponse* response, NSError* error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            //NSLog(@"SearchByItem_Response:%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
               dispatch_async(dispatch_get_main_queue(), ^{
                   [self stopLoading];
//                    [currentItemsArray removeAllObjects];
//                    [currentItemsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"items"]];
                   //MARK: Changes by ARUN
                   
                    delegate.detailArraySelectedIndex = 0;
                    [delegate.detailPageArray removeAllObjects];
                    [delegate.detailPageArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"items"]];
                   
                   [self LoadData];
                   
                    if ([[self safeObjectInDetailPageArrayForKey:@"item_approve"]intValue]==1) {
                        itemEnableFlag = YES;
                    }
                    _playerView.hidden = true;
                    //NSLog(@"CURRENT RESPONSE: %@",delegate.detailPageArray);
                    [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
                    [_moreItemLoader stopAnimation];
                    
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else{
                [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
                
            }
        }
        [_moreItemLoader stopAnimation];
        
    }];
    [dataTask resume];
}

#pragma mark CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString*)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc] init];
    NSString *urlString = [NSString stringWithFormat:@"%@getItems", restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSString *userUpdate = [NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@", restAuth, type, price, search_key, category_id, subcategory_id, user_id, item_id, seller_id, sorting_id, offset, limit, lat, lon, posted_within, distance, distance_type, lang_type];
    
    // Create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    
    // Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    //NSLog(@"GetItems_Url:%@", url);
    //NSLog(@"GetItems_Params:%@", userUpdate);
    
    // Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (data != nil) {
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSMutableDictionary *temp = [[NSMutableDictionary alloc] init];
                    [temp addEntriesFromDictionary:responseDictionary];
                    
                    NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc] init];
                    [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                    
                    [moreItemsArray removeAllObjects];
                    [moreItemsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                    
                    [moreItemsgridView reloadData];
                    
                    [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
                    [_moreItemLoader stopAnimation];
                    
                    // Release memory to avoid leaks
                    [temp release];
                    [defaultDict release];
                });
            } else if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"error"]) {
                [HSUtility adminDisable];
            } else {
                [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
            }
        }
        [_moreItemLoader stopAnimation];
    }];
    [dataTask resume];
}

-(void)getRelatedProduct {
    if ([self.videoPage isEqualToString:@"true"]) {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc] init];
        NSString *urlString = [NSString stringWithFormat:@"%@getuserproducts", restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];

        NSString *userUpdate = [NSString stringWithFormat:@"%@&category_id=%@&subcategory_id=%@&user_id=%@&product_id=%@&lang_type=%@", restAuth, self.category_id, self.subcategory_id, [[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"], self.product_Id, [delegate languageSelected]];
        //NSLog(@"RELATED PRODUCT URL %@", url);
        //NSLog(@"RELATED PRODUCT REQUEST %@", userUpdate);

        // Create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        
        // Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];

        // Apply the data to the body
        [urlRequest setHTTPBody:data1];

        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if (data != nil) {
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {

                    //NSLog(@"RELATED PRODUCT RESPONSE %@", responseDictionary);
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc] init]; // Create the dictionary
                        [temp addEntriesFromDictionary:responseDictionary]; // Add entries from response

                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc] init]; // Create another dictionary
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];

                        // Use the data in `defaultDict` to populate `relatedItemsArray`
                        [relatedItemsArray removeAllObjects];
                        [relatedItemsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                        [relatedItemsgridView reloadData];

                        [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                        [_relatedItemLoader stopAnimation];

                        // Release the dictionaries to avoid memory leaks (only needed in MRC)
                        [temp release];
                        [defaultDict release];
                    });

                } else if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"error"]) {
                    [HSUtility adminDisable];
                } else {
                    [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                }
            }
            [_relatedItemLoader stopAnimation];
        }];
        [dataTask resume];

    } else {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc] init];
        NSString *urlString = [NSString stringWithFormat:@"%@getuserproducts", restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];

        NSString *userUpdate = [NSString stringWithFormat:@"%@&category_id=%@&subcategory_id=%@&user_id=%@&product_id=%@&lang_type=%@", restAuth, [self safeObjectInDetailPageArrayForKey:@"category_id"], [self safeObjectInDetailPageArrayForKey:@"subcat_id"], [[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"], [self safeObjectInDetailPageArrayForKey:@"id"], [delegate languageSelected]];

        //NSLog(@"RELATED PRODUCT REQUEST %@", userUpdate);

        // Create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];

        // Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];

        // Apply the data to the body
        [urlRequest setHTTPBody:data1];

        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if (data != nil) {
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {

                    //NSLog(@"RELATED PRODUCT RESPONSE %@", responseDictionary);
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc] init]; // Create the dictionary
                        [temp addEntriesFromDictionary:responseDictionary]; // Add entries from response

                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc] init]; // Create another dictionary
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];

                        // Use the data in `defaultDict` to populate `relatedItemsArray`
                        [relatedItemsArray removeAllObjects];
                        [relatedItemsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                        [relatedItemsgridView reloadData];

                        [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                        [_relatedItemLoader stopAnimation];

                        // Release the dictionaries to avoid memory leaks (only needed in MRC)
                        [temp release];
                        [defaultDict release];
                    });

                } else if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"error"]) {
                    [HSUtility adminDisable];
                } else {
                    [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                }
            }
            [_relatedItemLoader stopAnimation];
        }];
        [dataTask resume];
    }
}


#pragma mark - LIKE button performance

#pragma mark views and likes in short code

-(NSString *)abbreviateNumber:(int)num withDecimal:(int)dec {
    
    NSString *abbrevNum = [NSString stringWithFormat:@"%d",num];
    float number = (float)num;
    
    NSArray *abbrev = @[@"K", @"M", @"B"];
    
    for (int i = (unsigned)[abbrev count]-1; i >= 0; i--) {
        
        // Convert array index to "1000", "1000000", etc
        int size = pow(10,(i+1)*3);
        
        if(size <= number) {
            // Here, we multiply by decPlaces, round, and then divide by decPlaces.
            // This gives us nice rounding to a particular decimal place.
            number = round(number*dec/size)/dec;
            
            NSString *numberString = [self floatToString:number];
            
            // Add the letter for the abbreviation
            abbrevNum = [NSString stringWithFormat:@"%@%@", numberString, [abbrev objectAtIndex:i]];
        }
    }
    return abbrevNum;
}
- (NSString *) floatToString:(float) val {
    
    NSString *ret = [NSString stringWithFormat:@"%.1f", val];
    unichar c = [ret characterAtIndex:[ret length] - 1];
    
    while (c == 48 || c == 46) { // 0 or .
        ret = [ret substringToIndex:[ret length] - 1];
        c = [ret characterAtIndex:[ret length] - 1];
    }
    return ret;
}

-(void) likeButtonTapped:(id)sender
{
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag)
        {
            if(Likeflag){
                Likeflag = NO;
                [likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
//                self.refreshInfo(YES);
                if (self.refreshInfo) {
                    self.refreshInfo(YES);
                } else {
                    //NSLog(@"refreshInfo block is nil");
                }
                delegate.likedyes = @"no";
            }
            else
            {
                Likeflag = YES;
                [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
//                self.refreshInfo(NO);
                if (self.refreshInfo) {
                    self.refreshInfo(NO);
                } else {
                    //NSLog(@"refreshInfo block is nil");
                }
                delegate.likedyes = @"yes";
            }
            
            
            //        [self startFlashingbutton];
            //            [self performSelectorInBackground:@selector(LikeItemAPI) withObject:nil];
            [self performSelectorOnMainThread:@selector(LikeItemAPI) withObject:nil waitUntilDone:YES];
        }
        else
        {
            
            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [self.navigationController pushViewController:pageObj animated:YES];
                [pageObj release];
    }
}

-(void) LikeItemAPI
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            int likecount=[[self safeObjectInDetailPageArrayForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                //NSLog(@"RESULT:%@",responseDictionary);
                if([[responseDictionary objectForKey:@"result"]isEqualToString:@"Item Liked Successfully"])
                {
                    likecount=likecount+1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"liked"];
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        NSMutableDictionary *mutableDictionary = [delegate.detailPageArray[delegate.detailArraySelectedIndex] mutableCopy];
                        [mutableDictionary setObject:@"yes" forKey:@"liked"];
                        delegate.detailPageArray[delegate.detailArraySelectedIndex] = mutableDictionary;
                        [mutableDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        if([[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue]==0){
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }else{
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }
                        //[likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
                    });
                }else{
                    likecount=likecount-1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableDictionary *mutableDictionary = [delegate.detailPageArray[delegate.detailArraySelectedIndex] mutableCopy];
                        [mutableDictionary setObject:@"no" forKey:@"liked"];
                        delegate.detailPageArray[delegate.detailArraySelectedIndex] = mutableDictionary;
                        [mutableDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];

//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"liked"];
//                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        if([[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue]==0){
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }else{
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[self safeObjectInDetailPageArrayForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }
                    });
                }
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma mark  animate like btn

-(void) startFlashingbutton
{
    if (buttonFlashing) return;
    buttonFlashing = YES;
    likeButton.alpha = 1.0f;
}

-(void) stopFlashingbutton
{
    if (!buttonFlashing) return;
    buttonFlashing = NO;
}


#pragma mark - OMNIGridView

- (OmniGridCell *)gridCellAt:(OmniGridLoc *)gridLoc inGridView:(OmniGridView *)gridView {
    OmniGridCell *gridCell = [gridView dequeueReusableGridCell];
    if (!gridCell)
    {
        gridCell = [[OmniGridCell alloc] init];
        
    }
    NSMutableArray * resultArray = [[[NSMutableArray alloc] init] autorelease];
    if (gridView.tag == 7000) {
        resultArray = moreItemsArray;
    }else{
        resultArray = relatedItemsArray;
    }
    if ([delegate connectedToNetwork] && [resultArray count]!=0 && [resultArray count]>gridLoc.col)
    {
        float gridWidth = (delegate.windowWidth/2)-25;
        if (gridLoc.col==0)
        {
            gridWidth = (delegate.windowWidth/2)-10;
        }
        else
        {
            gridWidth = (delegate.windowWidth/2)-10;
        }
        float gridHeight = 250.0;
        UIScrollView * itemScrollView = [[[UIScrollView alloc]init] autorelease];
        if(gridLoc.col==0)
        {
            [itemScrollView setFrame:CGRectMake(5,0, gridWidth-5,gridHeight)];
        }
        else
        {
            [itemScrollView setFrame:CGRectMake(5,0, gridWidth-5,gridHeight)];
        }
        [itemScrollView setUserInteractionEnabled:YES];
        [itemScrollView setBackgroundColor:whitecolor];
        itemScrollView.layer.cornerRadius=2;
        itemScrollView.layer.masksToBounds=YES;
        
        //NSLog(@"RESULTARRAY: %@",resultArray);
        UIImageView * imageView = [[[UIImageView alloc]init]autorelease];
        [imageView setBackgroundColor:whitecolor];
        [imageView setFrame:CGRectMake(0,0,itemScrollView.frame.size.width,gridHeight-78)];
        [imageView setContentMode:UIViewContentModeScaleAspectFill];
        [imageView setTag:66];
        [imageView setUserInteractionEnabled:YES];
        imageView.layer.masksToBounds=YES;
        if ([[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"photos"]count]!=0)
        {
            [imageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        }else{
                    //NSLog(@"VIDEOPAGEURL: %@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"stream_thumbnail"]);
                    [imageView sd_setImageWithURL:[NSURL URLWithString:[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"stream_thumbnail"]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            
                UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                [playIconView setFrame:CGRectMake((imageView.frame.size.width/2) -20,(imageView.frame.size.height/2)-20, 40, 40)];
                [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                [imageView addSubview:playIconView];
        }
        [imageView setContentMode:UIViewContentModeScaleAspectFill];
        imageView.layer.masksToBounds=YES;
        [itemScrollView addSubview:imageView];
        
        UIImageView * PlaceholderImage =[[[UIImageView alloc]init] autorelease];
        [PlaceholderImage setImage:[UIImage imageNamed:@"ItemTransparentImg"]];
        [PlaceholderImage setFrame:CGRectMake(0, imageView.frame.size.height-50, itemScrollView.frame.size.width,50 )];
        [itemScrollView addSubview:PlaceholderImage];
        
        UILabel * productType = [[[UILabel alloc] init] autorelease];
        [productType setFont:[UIFont fontWithName:appFontRegular size:15]];
        [productType setTextColor:whitecolor];
        [productType setBackgroundColor:clearcolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        if([[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                [productType setText:[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]]];
                if([[NSString stringWithFormat:@"\n%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                }
                
            }else{
                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
                
            }
        }else{
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
            
        }
        [productType setFrame:CGRectMake(itemScrollView.frame.size.width-productType.intrinsicContentSize.width-15, -2, productType.intrinsicContentSize.width+10, 30)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
//            [productType setFrame:CGRectMake(15, -2, productType.intrinsicContentSize.width+10, 30)];
        }
        [itemScrollView addSubview:productType];
        
        UILabel * PostedTime = [[[UILabel alloc] init] autorelease];
        [PostedTime setFont:[UIFont fontWithName:appFontRegular size:13]];
        [PostedTime setTextColor:whitecolor];
        [PostedTime setBackgroundColor:clearcolor];
        [PostedTime setTextAlignment:NSTextAlignmentRight];
        double unixTimeStamp =[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"posted_time"] doubleValue];
        NSTimeInterval timeInterval=unixTimeStamp;
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
        NSString *dateString=[dateFormatter1 stringFromDate:date];
        [PostedTime setText:[NSDate dateDiff:dateString]];
        
        [PostedTime setFrame:CGRectMake(0, imageView.frame.size.height-30,  itemScrollView.frame.size.width-5,30)];
        [itemScrollView addSubview:PostedTime];
        
        UIView * headerView = [[[UIView alloc]init]autorelease];
        [headerView setBackgroundColor:[UIColor whiteColor]];
        [headerView setFrame:CGRectMake(0,gridHeight-78,itemScrollView.frame.size.width,78)];
        [itemScrollView addSubview:headerView];
        
        NSArray * currency =[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        //NSLog(@"currency:%@",currency);
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * priceLable = [[[UILabel alloc]init]autorelease];
        [priceLable setTag:22];
        [priceLable setFrame:CGRectMake(10, 0, itemScrollView.frame.size.width-10, 30)];
        
//        if ([[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]intValue]!=0)
        /*
        if ([[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]floatValue]!=0 || [[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]floatValue]>=0)

        {
            priceLable.text = [NSString stringWithFormat:@"%@%@",currencyformat,[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]];
        }
        else
        {
            priceLable.text = [NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]];
            
        }
        */
        NSString *productprice = [[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"];
        if([productprice isEqual: @"0"] || [productprice integerValue]==0){
            priceLable.text = [NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]];
        }else{
            priceLable.text = [NSString stringWithFormat:@"%@%@",currencyformat,[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]];
        }
        [priceLable setFont:[UIFont fontWithName:appFontBold size:15]];
        [priceLable setTextColor:AppTextColor];
        [priceLable setBackgroundColor:clearcolor];
        [headerView addSubview:priceLable];
        
        UILabel * itemnameLable = [[[UILabel alloc]init]autorelease];
        [itemnameLable setTag:11];
        [itemnameLable setFrame:CGRectMake(10, 18, itemScrollView.frame.size.width-10,30 )];
        
        itemnameLable.text  = [[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_title"];
        [itemnameLable setFont:[UIFont fontWithName:appFontRegular size:17]];
        [itemnameLable setTextColor:AppTextColor];
        [itemnameLable setBackgroundColor:clearcolor];
        [headerView addSubview:itemnameLable];
        
        UIView * bottomView = [[[UIView alloc]init]autorelease];
        [bottomView setFrame:CGRectMake(0, 48, itemScrollView.frame.size.width, 1)];
        [bottomView setBackgroundColor:BackGroundColor];
        [headerView addSubview:bottomView];
        
        UILabel * locationLable = [[[UILabel alloc]init]autorelease];
        [locationLable setTag:11];
        [locationLable setFrame:CGRectMake(10, 48, itemScrollView.frame.size.width-10,30 )];
        locationLable.text  = [[resultArray objectAtIndex:gridLoc.col]objectForKey:@"location"];
        [locationLable setFont:[UIFont fontWithName:appFontRegular size:12]];
        [locationLable setTextColor:ThirdryTextColor];
        [locationLable setBackgroundColor:clearcolor];
        [headerView addSubview:locationLable];
        
      
        [itemImageScrollView setUserInteractionEnabled:YES];
        [gridCell addSubview:itemScrollView];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){

            [priceLable setTextAlignment:NSTextAlignmentRight];
            [itemnameLable setTextAlignment:NSTextAlignmentRight];
            [locationLable setTextAlignment:NSTextAlignmentRight];

            [productType  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [priceLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [locationLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [itemnameLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [PostedTime setFrame:CGRectMake(10, imageView.frame.size.height-30,  itemScrollView.frame.size.width-5,30)];
            [PostedTime  setTransform:CGAffineTransformMakeScale(-1, 1)];

        }else{
            [priceLable setTextAlignment:NSTextAlignmentLeft];
            [itemnameLable setTextAlignment:NSTextAlignmentLeft];
            [locationLable setTextAlignment:NSTextAlignmentLeft];
        }
        
        if (gridView.tag == 7000) {
            UITapGestureRecognizer *rec = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(moreitemGestureAction:)];
            [gridCell addGestureRecognizer:rec];
        }else{
            UITapGestureRecognizer *rec = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(relateditemGestureAction:)];
            [gridCell addGestureRecognizer:rec];
        }
       
        gridCell.userInteractionEnabled = YES;
        [gridCell setTag:gridLoc.col];
        
    }
    return gridCell;
}


- (float)gridCellHeightInGridView:(OmniGridView *)gridView {
    return 250;
}

- (float)gridCellWidthInGridView:(OmniGridView *)gridView {
    
    return (delegate.windowWidth/2)-10;
}

- (int)numberOfGridCellsInRow:(int)row inGridView:(OmniGridView *)gridView
{
    return 1;
    
}

- (int)numberOfRowsInGridView:(OmniGridView *)gridView {
    
    NSMutableArray * resultArray = [[[NSMutableArray alloc] init]autorelease];
    if (gridView.tag == 7000) {
        resultArray = moreItemsArray;
    }else{
        resultArray = relatedItemsArray;
    }
    
    if ([resultArray count]==0)
    {
        return 1;
        
    }
    else
    {
        return (int)[resultArray count];
    }
}
-(void)gridView:(OmniGridView *)gridView didSelectCellAtLoc:(OmniGridLoc *)gridLoc
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        reloadFlag = NO;
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        
        NSMutableArray * resultArray = [[[NSMutableArray alloc] init]autorelease];
        if (gridView.tag == 7000) {
            resultArray = moreItemsArray;
        }else{
            resultArray = relatedItemsArray;
        }
        
        int viewCount =[[[resultArray objectAtIndex:(int)gridLoc.col]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[resultArray objectAtIndex:(int)gridLoc.col]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        
        [detailPage detailPageArray:resultArray selectedIndex:(int)gridLoc.col];
        detailPage.refreshInfo = ^(BOOL shouldRefresh) {
            if (shouldRefresh) {
                // Code to refresh information
                //NSLog(@"Refreshing information");
            } else {
                //NSLog(@"Not refreshing information");
            }
        };
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}

#pragma mark  select more item Gesture Action
-(void)moreitemGestureAction:(UITapGestureRecognizer *) sender
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        
        reloadFlag = NO;
        
        int viewCount = [[[moreItemsArray objectAtIndex:(int)sender.view.tag] objectForKey:@"views_count"] intValue];

//        int viewCount =[[[moreItemsArray objectAtIndex:(int)(UIGestureRecognizer*)[sender.view tag]]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[moreItemsArray objectAtIndex:(int)sender.view.tag] setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        [detailPage detailPageArray:moreItemsArray selectedIndex:(int)sender.view.tag];
//        detailPage.itemPage = @"true";
//        detailPage.stream_thum = [[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]stringValue];
        detailPage.stream_url = [[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]stringValue];
        detailPage.product_Id = [[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"id"]stringValue];
        
        if ([[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]isEqualToString:@""]){
        }else{
            detailPage.stream_thum = [[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]stringValue];
            detailPage.itemPage = @"true";
            detailPage.video_id = [[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"video_id"];
        }
        
        //NSLog(@"ProductID %@",[[[moreItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"id"]stringValue]);
        detailPage.refreshInfo = ^(BOOL shouldRefresh) {
            if (shouldRefresh) {
                // Code to refresh information
                //NSLog(@"Refreshing information");
            } else {
                //NSLog(@"Not refreshing information");
            }
        };
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}
-(void)relateditemGestureAction:(UITapGestureRecognizer *) sender
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        
        reloadFlag = NO;
        int viewCount =[[[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[relatedItemsArray objectAtIndex:(int)sender.view.tag]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        [detailPage detailPageArray:relatedItemsArray selectedIndex:(int)sender.view.tag];
//        detailPage.itemPage = @"true";

        detailPage.stream_url = [[[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]stringValue];
 
        
        if ([[[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]isEqualToString:@""]){
        }else{
            detailPage.stream_thum = [[[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"stream_thumbnail"]stringValue];
            detailPage.itemPage = @"true";
            detailPage.video_id = [[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"video_id"];
        }
        
        detailPage.product_Id = [[[relatedItemsArray objectAtIndex:(int)sender.view.tag]objectForKey:@"id"]stringValue];
        detailPage.refreshInfo = ^(BOOL shouldRefresh) {
            if (shouldRefresh) {
                // Code to refresh information
                //NSLog(@"Refreshing information");
            } else {
                //NSLog(@"Not refreshing information");
            }
        };
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}
#pragma mark - Report product
-(void)reportThisItem
{

    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        NSString * message;
        if ([[[self safeObjectInDetailPageArrayForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
        {
            message = [delegate.languageDict objectForKey:@"Did you like to undo report this item?"];
        }
        else
        {
            message = [delegate.languageDict objectForKey:@"Did you like to report this item?"];
        }
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        //-(void)reportitem:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)item_id ;
                                        
                                        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                                        NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
                                        NSURL *url = [NSURL URLWithString:urlString];
                                        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self safeObjectInDetailPageArrayForKey:@"id"]];
            //NSLog(@"REPORTBASEURL: %@",url);
            //NSLog(@"REPORTBASEPARAMS: %@",userUpdate);
                                        //create the Method "GET" or "POST"
                                        [urlRequest setHTTPMethod:@"POST"];
                                        [urlRequest setURL:url];
                                        //Convert the String to Data
                                        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
                                        
                                        //Apply the data to the body
                                        [urlRequest setHTTPBody:data1];
                                        
                                        NSURLSession *session = [NSURLSession sharedSession];
                                        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                                            if(data!=nil){
                                                NSError *parseError = nil;
                                                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                                //NSLog(@"REPORTBASEPARAMS: %@",responseDictionary);
                                                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                                                {
                                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                        
                                                        if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
                                                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"report"];
                                                            [reportItemLabel setText:[delegate.languageDict objectForKey:@"undo_report"]];
                                                            [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
                                                            [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
                                                            
                                                        }
                                                        else
                                                        {
                                                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"report"];
                                                            
                                                            [reportItemLabel setText:[delegate.languageDict objectForKey:@"report_product"]];
                                                            [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_product"] forState:UIControlStateNormal];
                                                            [self showAlertconroll:[delegate.languageDict objectForKey:@"unreported_successfully"] tag:0];
                                                        }
                                                    });
                                                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                                    [HSUtility adminDisable];
                                                }
                                            }
                                        }];
                                        [dataTask resume];
                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        
        [alert addAction:noButton];
        [self presentViewController:alert animated:YES completion:nil];
 
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [self.navigationController pushViewController:pageObj animated:YES];
                [pageObj release];
    }
    
}

#pragma mark - TextView Delegates
- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    if (textField.tag == 10) {
        numberToolbar.hidden = NO;
       // [textField setKeyboardType:UIKeyboardTypeDecimalPad];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }else{
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
}
-(void)textFieldDidEndEditing:(UITextField *)textField
{
    [self.view endEditing:YES];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    [self.view endEditing:YES];
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    [self.view endEditing:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    
    [self.view endEditing:YES];
    
    return YES;
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
//    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range withString:string];
    if(textField.tag==10){
        
//        NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        
        NSCharacterSet *nonNumberSet = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789."] invertedSet];
        
        // allow backspace
        if (range.length == 0 && [string length] == 0){
            return YES;
        }
        if ([string isEqualToString:@"."] ){
            if (range.location == 0) {
                return NO;
            }
            if(dotLocation == 0){
                dotLocation = range.location;
                return YES;
            }
            else{
                return NO;
            }
        }
        if (range.location == dotLocation && string.length==0) {
            dotLocation = 0;
        }
        if (dotLocation > 0 && range.location > dotLocation+2) {
            return NO;
        }
        if(range.location >= 6)
        {
            //dotLocation = range.location;
            if (dotLocation>=6 || string.length==0) {
                return YES;
            }
            else if(range.location > dotLocation+2){
                return NO;
            }
            
        }
        
        NSString *newValue = [[textField text] stringByReplacingCharactersInRange:range withString:string];
        newValue = [[newValue componentsSeparatedByCharactersInSet:nonNumberSet] componentsJoinedByString:@""];
        textField.text = newValue;
        
        return NO;
        
        
        //return resultText.length <= 9;
    }
    else{
        return YES;
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    
    if([textView.text length]>0){
        NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
        if([lastChar isEqualToString:@" "]){
            if([text isEqualToString:lastChar]){
                return NO;
            }
        }
    }
    if([text isEqualToString:@"\n"])
    {
        [textView resignFirstResponder];
        return NO;
    }
    return makeAnOfferTxtView.text.length + (text.length - range.length) <= 180;
    return YES;
}


-(void) textViewDidChange:(UITextView *)textView
{
    
    if(![textView hasText])
    {
        lblPlaceholder.hidden = NO;
    }
    else
    {
        lblPlaceholder.hidden = YES;
    }
    
}


- (BOOL) textViewShouldBeginEditing:(UITextView *)textView {
    
    UITextView *dummyTxtView = [self.view viewWithTag:101];
    UITextView *dummyTxtView1 = [self.view viewWithTag:201];
    UITextView *dummyTxtView2 = [self.view viewWithTag:202];
    
    
    if (dummyTxtView)
    {
        
        dummyTxtView.text = textView.text;
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
    if (dummyTxtView1){
        //        textView.text = @"";
        dummyTxtView2.text = [delegate.languageDict objectForKey:@"type_your_message"];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
    if (dummyTxtView2){
        //        textView.text = @"";//
        dummyTxtView1.text = [delegate.languageDict objectForKey:@"type_your_offer"];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
    
    if (![textView hasText])
    {
        lblPlaceholder.hidden = NO;
    }
    else
    {
        lblPlaceholder.hidden = YES;
    }
    return YES;
    
    
}

-(BOOL) textViewShouldEndEditing:(UITextView *)textView
{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    return YES;
    
}


- (void) keyboardWillShow:(NSNotification *)note
{
    // Assign new frame to your view
    if (typeYourOfferTxtView) {
        [makeAnOfferBG setFrame:CGRectMake(0, -255, delegate.windowWidth, delegate.windowHeight)];
        
        //here taken -110 for example i.e. your view will be scrolled to -110. change its value according to your requirement.
        
    }
    
    if (makeAnOfferTxtView) {
        [makeAnOfferBG setFrame:CGRectMake(0, -210, delegate.windowWidth, delegate.windowHeight)]; //here taken -110 for example i.e. your view will be scrolled to -110. change its value according to your requirement.
        
    }
    
    
}

- (void) keyboardWillHide:(NSNotification *)note
{
    [makeAnOfferBG setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    
}




#pragma mark - Alert
-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: @""
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                            
                                                        }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}




- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
    //NSLog(@"shouldReceiveTouch");
    
    
    return YES;
}

#pragma mark TableViewDelagate
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 30;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 0;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    return cell;
    
}
#pragma mark TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (void)dealloc {
    [makeAnOfferBG release];
    [makeAnOffUserImageView release];
    [typeYourOfferTxtView release];
    [makeAnOfferTxtView release];
    [makeoffersendBtn release];
    [makeANOfferUserNameLabel release];
    [makeOffbgBtn release];
    [makeAnView release];
    [_offerCustomView release];
    [_playerView release];
    [_buyNowmultiColorLoader release];
    [_docController release];
    [_itemPage release];
    [_moreItemLoader release];
    [_multiColorLoader release];
    [_popup release];
    [_relatedItemLoader release];
    [_stream_thum release];
    [_stream_url release];
    [_video_id release];
    [bannerView1 release];
    [category_id release];
    [itsLiked release];
    [productName release];
    
    [productPrice release];
    [product_Id release];
    [seller_Id release];
    [subcategory_id release];
    [videoPage release];

    [super dealloc];
}

/**
 Right now we are not using this function it will be used in the future
 */

-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex
{
    //NSLog(@"%@",locdetailPageArray);
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    detailSelectedIndex = selectedIndex;
    detailItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    [detailItemsArray addObjectsFromArray:locdetailPageArray];
    delegate.detailArraySelectedIndex = selectedIndex;
    [delegate.detailPageArray removeAllObjects];
    [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
}

// Called when sharing succeeds
- (void)sharer:(id<FBSDKSharing>)sharer didCompleteWithResults:(NSDictionary<NSString *, id> *)results {
    //NSLog(@"Sharing succeeded: %@", results);
}

// Called when sharing fails
- (void)sharer:(id<FBSDKSharing>)sharer didFailWithError:(NSError *)error {
    //NSLog(@"Sharing failed with error: %@", error.localizedDescription);
}

// Called when sharing is canceled
- (void)sharerDidCancel:(id<FBSDKSharing>)sharer {
    //NSLog(@"Sharing canceled");
}
@end

