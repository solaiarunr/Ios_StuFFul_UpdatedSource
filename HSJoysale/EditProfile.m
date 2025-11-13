//
//  EditProfile.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/08/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "EditProfile.h"
#import "ChangePassword.h"
#import "LanguagePage.h"
#import "EditProfileImagePage.h"
#import "welcomeScreen.h"
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import "JSON.h"
#import "PaymentInfoPage.h"
#import <libPhoneNumber_iOS/NBPhoneNumberUtil.h>

@interface EditProfile ()<UINavigationControllerDelegate,UIImagePickerControllerDelegate,UIActionSheetDelegate>

@end

@implementation EditProfile
@synthesize popup;

- (void)viewDidLoad {
    //Initialization
    
    [FUIAuth defaultAuthUI].delegate = self; // delegate should be retained by you!
    FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:[FUIAuth defaultAuthUI]];
    [FUIAuth defaultAuthUI].providers = @[phoneProvider];
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
    fbVerifyArray = [[NSMutableArray alloc] initWithCapacity:0];
    [fbVerifyArray addObject:@""]; //id
    [fbVerifyArray addObject:@""]; //Firstname
    [fbVerifyArray addObject:@""]; //lastname
    [fbVerifyArray addObject:@""]; //email
    [fbVerifyArray addObject:@""]; //phonenumber
    [fbVerifyArray addObject:@""]; //profileurl
    [[NSUserDefaults standardUserDefaults]setObject:@"true" forKey:@"profile_updated"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    alertShow = false;

    statusBarView = [UIView new];
    
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];

    }
  //  [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    //Account Kit Init
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
//  self.navigationController.interactivePopGestureRecognizer.delegate = self;
    //Properties
    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [bottomView addSubview:viewlabel];
    
    [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    if (is_iPhoneX) {
        [editProfileTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, mainView.frame.size.height-95)];
        [bottomView setFrame:CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80)];
        savebtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);
    }else{
        [editProfileTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, mainView.frame.size.height-55)];
        [bottomView setFrame:CGRectMake(0, mainView.frame.size.height-55, delegate.windowWidth, 55)];
    }
    [editProfileTableview setBackgroundColor:BackGroundClearColor];
    [gallerycontentView setFrame:CGRectMake((delegate.windowWidth/2)-(gallerycontentView.frame.size.width/2),((delegate.windowHeight-55)/2)-(gallerycontentView.frame.size.height/2),gallerycontentView.frame.size.width,gallerycontentView.frame.size.height)];
    [OTPcontentView setFrame:CGRectMake((delegate.windowWidth/2)-(OTPcontentView.frame.size.width/2),((delegate.windowHeight-55)/2)-(OTPcontentView.frame.size.height/2),OTPcontentView.frame.size.width,OTPcontentView.frame.size.height)];

    [OTPcontentView setFrame:CGRectMake(10, ((delegate.windowHeight-55)/2)-55, delegate.windowWidth-20, 110)];
    [galleryView setHidden:YES];
    [OTPView setHidden:YES];
    numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 44)];
    numberToolbar.barTintColor=AppThemeColor;
    [numberToolbar sizeToFit];
    UIBarButtonItem *flex = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:self action:nil] autorelease];
    UIBarButtonItem *rightButton = [[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(doneWithNumberPad)];
    [rightButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                         [UIFont fontWithName:appFontBold size:15.0], NSFontAttributeName,
                                         whitecolor, NSForegroundColorAttributeName,
                                         nil] forState:UIControlStateNormal];
    numberToolbar.items = [NSArray arrayWithObjects:flex, rightButton, nil];
    [OTPBtn setBackgroundColor:AppThemeColor];
    [savebtn setBackgroundColor:AppThemeColor];
    [cameraBg setBackgroundColor:AppThemeColor];
    [OTPBtn.titleLabel setFont:ButtonFont];
    showChange=NO;
    editFlag = NO;
    
    fbVerifyBtn = NO;
    [self loadUserProfile];
    //Function Call
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma  mark viewwillappear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}

-(void)viewWillAppear:(BOOL)animated{
    [self viewAppearance];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    [self setNeedsStatusBarAppearanceUpdate];
    [self loadingIndicator];
//    [self loadUserProfile];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self barButtonFunction];
    [savebtn setTitle:[delegate.languageDict objectForKey:@"save"] forState:UIControlStateNormal];
    [savebtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    [savebtn.titleLabel setFont:ButtonFont];
    [savebtn.layer setCornerRadius:2];
    [savebtn.layer setMasksToBounds:YES];
    [editProfileTableview reloadData];
    [statusBarView setHidden:NO];
    [super viewWillAppear:YES];
}
#pragma mark - appearance
- (void) viewAppearance
{
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [editProfileTableview setHidden:YES];
    [bottomView setHidden:YES];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [editProfileTableview setHidden:NO];
    [bottomView setHidden:NO];
}

-(void) startsaveLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}

-(void) stopSaveLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
  //  self.navigationController.view.backgroundColor = whitecolor;
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"edit_profile"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma mark goto previous page

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Data parsing

- (void) loadUserProfile
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        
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
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            [delegate.userDetailTempArray removeAllObjects];
                            [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                      
                        
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"city"] forKey:@"profile_city"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[[responseDictionary objectForKey:@"result"]objectForKey:@"kevin_payment_details"]objectForKey:@"bank_account_name"] forKey:@"Bankacname"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[[responseDictionary objectForKey:@"result"]objectForKey:@"kevin_payment_details"]objectForKey:@"bank_account_number"] forKey:@"Bankacnum"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"state"] forKey:@"profile_state"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country"] forKey:@"profile_country"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"location"] forKey:@"profile_location"];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [editProfileTableview reloadData];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

-(void)getOtp
{

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Getotp",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&mob_no=%@&country_code=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"],[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country_code"]];
        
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
                
                    dispatch_async(dispatch_get_main_queue(),
                ^{
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        [OtpTextField setText:@""];
                        [self ShowOTPPopup];
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"0" forKey:@"mobile_no"];
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[responseDictionary objectForKey:@"message"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                    }
                    [OTPBtn setEnabled:YES];
                    [self performSelectorOnMainThread:@selector(stopSaveLoading) withObject:nil waitUntilDone:YES];

                
                });
                    
            }
        }];
        [dataTask resume];
}

-(void)confirmOtp
{
    if (OtpTextField.text.length!=0)
    {
    
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@Confirmotp",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&otp=%@&mob_no=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],OtpTextField.text,[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]];
            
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
                    
                        dispatch_async(dispatch_get_main_queue(),
                        ^{
                            [OTPBtn setEnabled:YES];
                            
                            if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {
                                [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"true" forKey:@"mob_no_verify"];
                                
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                             message:[responseDictionary objectForKey:@"message"]
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                                showChange=NO;
                                                                [self changeMobShowhide];
                                                                [OTPView setHidden:YES];
                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];
                       
                                
                                
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }else{
                                
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                             message:[responseDictionary objectForKey:@"message"]
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                              
                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];
                                
                            
                            }
                        });
                    }
            }];
            [dataTask resume];
        }
    else
    {
        [OTPBtn setEnabled:YES];
        
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Enter the correct verification code"]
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

-(void)verifyFaceBookid
{
    fbVerifyBtn=YES;
//    -(void)Editprofile:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)fb_email :(NSString *)fb_firstname :(NSString *)fb_lastname :(NSString *)fb_phone :(NSString *)fb_profileurl :(NSString *)full_name :(NSString *)user_img :(NSString *)facebook_id :(NSString *)mobile_no {
    
    NSString * mobileShow = @"";
    if (allowCallsflag)
    {
        mobileShow = @"true";
    }
    else
    {
        mobileShow = @"fales";
    }


        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Editprofile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&fb_email=%@&fb_firstname=%@&fb_lastname=%@&fb_phone=%@&fb_profileurl=%@&full_name=%@&user_img=%@&facebook_id=%@&mobile_no=%@&show_mobile_no=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[fbVerifyArray objectAtIndex:3],[fbVerifyArray objectAtIndex:1],[fbVerifyArray objectAtIndex:2],[fbVerifyArray objectAtIndex:4],[fbVerifyArray objectAtIndex:5],[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"],[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"],[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"facebook_id"],[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"],mobileShow];
        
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
                        [delegate.UserDetailArray removeAllObjects];
                        [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                        if (allowCallsflag)
                        {
                            [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"true" forKey:@"show_mobile_no"];
                            
                        }
                        else
                        {
                            [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"false" forKey:@"show_mobile_no"];
                        }
                        
                        if(fbVerifyBtn){
                            fbVerifyBtn=NO;
                        }else{
                            [delegate.userDetailTempArray removeAllObjects];
                            [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            
                            UIAlertController * alert = [UIAlertController
                                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                         message:[delegate.languageDict objectForKey:@"Successfully Changed"]
                                                         preferredStyle:UIAlertControllerStyleAlert];
                            UIAlertAction* yesButton = [UIAlertAction
                                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                        style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction * action) {
                                                            [self.navigationController popViewControllerAnimated:NO];

                                                        }];
                            [alert addAction:yesButton];
                            [self presentViewController:alert animated:YES completion:nil];
                     
                        }
                        [editProfileTableview reloadData];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}




-(void) verifyMobileNumberPopUp
{
    if (verifyView!=nil)
    {
        [[verifyView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    }
    
    

    
    
    verifyView = [UIView new];
    [verifyView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    [verifyView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    self.popup = [KOPopupView popupView];
    [self.popup.handleView addSubview:verifyView];
    verifyView.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                       self.popup.handleView.frame.size.height/2.0);
    
    UIView * moreView = [UIView new];
    [moreView setFrame:CGRectMake(30,((delegate.windowHeight-300)/2)+50,delegate.windowWidth-60,180)];
    [moreView setBackgroundColor:whitecolor];
    [moreView.layer setCornerRadius:5];
    [moreView.layer setMasksToBounds:YES];

    UIButton * closepopupBtn = [UIButton new];
    [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [verifyView addSubview:closepopupBtn];


    UILabel * headerLabel = [UILabel new];
    if([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
        [headerLabel setText:[delegate.languageDict objectForKey:@"Enter your number"]];
    }
    else
    {
        [headerLabel setText:[delegate.languageDict objectForKey:@"Change your number"]];
        
    }
    [headerLabel setFont:[UIFont fontWithName:appFontBold size:18]];
    
    
    
    UILabel * ccLable = [[[UILabel alloc]init]autorelease];
    [ccLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
    [ccLable setTextAlignment:NSTextAlignmentLeft];
    [ccLable setTextColor:headercolor];
    [ccLable setBackgroundColor:[UIColor clearColor]];
    [ccLable setNumberOfLines:0];
    [ccLable setLineBreakMode:NSLineBreakByWordWrapping];
    
    NSString * descSrting = [delegate.languageDict objectForKey:@"NumberDescription"];
    
    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:descSrting];
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//    paragraphStyle.alignment = NSTextAlignmentCenter;
    [paragraphStyle setLineSpacing:3.0];
    [ccLable setNumberOfLines:0];
    
    [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [descSrting length])];
    
    [ccLable setAttributedText:attributedText];

        ccTextField = [[[UITextField alloc] init] autorelease];
    
    [ccTextField setTextColor:headercolor];
    [ccTextField setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];

    if([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
        [ccTextField setText:@""];
    }else{
        [ccTextField setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]];
    }
    [ccTextField setText:@""];
    [ccTextField setPlaceholder:[delegate.languageDict objectForKey:@"countrycode"]];
    [ccTextField setTextColor:headercolor];
    [ccTextField setDelegate:self];
    [ccTextField setTextAlignment:NSTextAlignmentLeft];
    [ccTextField setTag:503];
    [ccTextField setKeyboardType:UIKeyboardTypeNumberPad];
    ccTextField.inputAccessoryView = numberToolbar;
    
    phoneTextField = [[[UITextField alloc] init] autorelease];
    
    [phoneTextField setTextColor:headercolor];
    [phoneTextField setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
    if([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
        [phoneTextField setText:@""];
    }else{
        [phoneTextField setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]];
    }
    [phoneTextField setText:@""];
    
    [phoneTextField setPlaceholder:[delegate.languageDict objectForKey:@"phonenumber"]];
    [phoneTextField setTextColor:headercolor];
    [phoneTextField setDelegate:self];
    [phoneTextField setTextAlignment:NSTextAlignmentLeft];
    [phoneTextField setTag:502];
    [phoneTextField setKeyboardType:UIKeyboardTypeNumberPad];
    phoneTextField.inputAccessoryView = numberToolbar;
    
    UIView * lineview = [[UIView alloc] init];
    [lineview setBackgroundColor:lineviewColor];
    

    UIButton *changeMobNumBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [changeMobNumBtn setBackgroundColor:[UIColor clearColor]];
    [changeMobNumBtn setTag:200];
    changeMobNumBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    [changeMobNumBtn setTitle:[delegate.languageDict objectForKey:@"verify"] forState:UIControlStateNormal];
    [changeMobNumBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    changeMobNumBtn.titleLabel.font=[UIFont fontWithName:appFontBold size:delegate.smallText];
    [changeMobNumBtn addTarget:self action:@selector(changeMobNumber) forControlEvents:UIControlEventTouchUpInside];
    if(editFlag){
        [changeMobNumBtn setHidden:NO];
    }else{
        [changeMobNumBtn setHidden:YES];
    }
    
    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [cancelBtn setBackgroundColor:[UIColor clearColor]];
    cancelBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [cancelBtn setTitleColor:graycolor forState:UIControlStateNormal];
    cancelBtn.titleLabel.font=[UIFont fontWithName:appFontBold size:delegate.smallText];
    [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];

//    [ccLable setTextAlignment:NSTextAlignmentCenter];

    [headerLabel setFrame:CGRectMake(15,10,delegate.windowWidth-80,30)];
    [ccLable setFrame:CGRectMake(15,50, delegate.windowWidth-80,40)];
    [ccTextField setFrame:CGRectMake(15,100, 100, 30)];
    [phoneTextField setFrame:CGRectMake(125,100,delegate.windowWidth-185, 30)];
    [lineview setFrame:CGRectMake(120,105, 1,20)];
    [changeMobNumBtn setFrame:CGRectMake(delegate.windowWidth-220,130,70, 30)];
    [cancelBtn setFrame:CGRectMake(delegate.windowWidth-140,130,70, 30)];

    [verifyView addSubview:moreView];

    [moreView addSubview:ccLable];
    [moreView addSubview:ccTextField];
    [moreView addSubview:lineview];
    [moreView addSubview:phoneTextField];
    [moreView addSubview:changeMobNumBtn];
    [moreView addSubview:cancelBtn];
    [moreView addSubview:headerLabel];
    [changeMobNumBtn setHidden:NO];
    
    
        /*if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [nameLable setTextAlignment:NSTextAlignmentRight];
            [ccLable setTextAlignment:NSTextAlignmentRight];
            [ccTextField setTextAlignment:NSTextAlignmentRight];
            [phoneTextField setTextAlignment:NSTextAlignmentRight];
            [verifiedlbl setTextAlignment:NSTextAlignmentLeft];
            editMobNumBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
            
            [ccTextField setFrame:CGRectMake(delegate.windowWidth-95, 62, 80, 30)];
            [changeMobNumBtn setFrame:CGRectMake(15, 62, changeMobNumBtn.titleLabel.intrinsicContentSize.width+10 , 30)];
            
            [phoneTextField setFrame:CGRectMake(changeMobNumBtn.frame.origin.x+changeMobNumBtn.titleLabel.intrinsicContentSize.width+30, 62, delegate.windowWidth-(changeMobNumBtn.frame.origin.x+changeMobNumBtn.titleLabel.intrinsicContentSize.width+30)-105-20, 30)];
            [lineview setFrame:CGRectMake(phoneTextField.frame.origin.x+phoneTextField.frame.size.width+10, 62, 1, 30)];
            
            [editMobNumBtn setFrame:CGRectMake(15, 5, 80 , 30)];
            
            
        }*/
        
        //  [self changeMobShowhide];
            
    [self.popup show];

}

-(void)cancelBtnTapped
{
    [ccTextField setText:@""];
    [phoneTextField setText:@""];
    [self.popup hideAnimated:TRUE];

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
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
                    [delegate.UserDetailArray removeAllObjects];
                    [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    [delegate.userDetailTempArray removeAllObjects];
                    [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];

}
-(void)closePopup
{
    [self.popup hideAnimated:TRUE];
}
#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if([delegate.userDetailTempArray count]!=0){
    return 4;
    }else{
        return 0;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{

    if(indexPath.section==0){
        if(indexPath.row==0)
            return 85;
    }else if(indexPath.section==1){
        if(indexPath.row==0){
            return 71;
        }else if(indexPath.row==1){
            return 71;
        }else if(indexPath.row==2){
            return 71;
        }else if(indexPath.row==3){
            return 75;
        }
    }else if(indexPath.section==2){
       if ([[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"bank_account_number"]  isEqual: @""]){
            return 80;
        }else {
            return 90;
        }
        
        
    }else if(indexPath.section==3){
        if(indexPath.row==0){
            return 71;
        }else if(indexPath.row==1){
            /*if(editFlag){
                return 101;
            }if(editFlag && ![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
                return 101;
            }
            else if([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
                return 101;
            }*/
            return 71;
        }else if(indexPath.row==2){
            if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"fb_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                return 51;
            }else{
                return 71;
            }
        }else if(indexPath.row==3){
            return 71;
        }
        else if(indexPath.row==4){
            return 55;
        }
    }else if(indexPath.section==4){
        return 55;
    }
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
        return 1;
    }else if(section==1){
        return 4;
    }else if(section==2){
        return 1;
    }else if(section==3){
        return 5;
    }else if(section==4){
        return 1;
    }
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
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
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:redcolor];

    if(indexPath.section==0){
        [contentView setBackgroundColor:whitecolor];
        [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 80)];
        UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
        [userImageview setFrame:CGRectMake(15,10,60,60)];
        
        NSLog(@"print user image::%@",[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]);
        
        if (![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"] isKindOfClass:[UIImage class]])
        {
            [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];

        }
        else
        {
            [userImageview setImage:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]];
        }

        [userImageview setContentMode:UIViewContentModeScaleAspectFill];
        userImageview.layer.cornerRadius = 30;
        userImageview.layer.masksToBounds=YES;
        [contentView addSubview:userImageview];
        NSLog(@"Image exists: %@", userImageview);
        
        UILabel * editLabel = [[[UILabel alloc]init]autorelease];
        [editLabel setText:[delegate.languageDict objectForKey:@"Edit"]];
        [editLabel setTextColor:headercolor];
        [editLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [editLabel setFrame:CGRectMake(85,10,delegate.windowWidth-100,60)];
        [editLabel setTextAlignment:NSTextAlignmentLeft];
        [contentView addSubview:editLabel];

        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 35, 20, 20)];
        [contentView addSubview:arrowImg];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [userImageview setFrame:CGRectMake(delegate.windowWidth-70,10,60,60)];
            [editLabel setFrame:CGRectMake(50,10,delegate.windowWidth-130,60)];
            [editLabel setTextAlignment:NSTextAlignmentRight];
            [arrowImg setFrame:CGRectMake(10, 35, 20, 20)];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];

        }
    }
    else if(indexPath.section==1){
        UILabel * nameLable = [[[UILabel alloc]init]autorelease];
        [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [nameLable setTextAlignment:NSTextAlignmentLeft];
        [nameLable setTextColor:SecondaryTextColor];
        [nameLable setFrame:CGRectMake(15,8,delegate.windowWidth-30,25)];
        [nameLable setBackgroundColor:clearcolor];
        [contentView addSubview:nameLable];

        if(indexPath.row==0){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            
            [nameLable setText:[delegate.languageDict objectForKey:@"Name"]];

            UITextField * nameTextField = [[[UITextField alloc] init] autorelease];
            [nameTextField setFrame:CGRectMake(15, 32, delegate.windowWidth-30, 30)];
            [nameTextField setTextColor:headercolor];
            [nameTextField setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [nameTextField setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"full_name"]];
            [nameTextField setTextColor:headercolor];
            [nameTextField setDelegate:self];
            [nameTextField setTextAlignment:NSTextAlignmentLeft];
            [nameTextField setTag:501];
            [contentView addSubview:nameTextField];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [nameTextField setTextAlignment:NSTextAlignmentRight];
            }
        }else if(indexPath.row==1){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            
            [nameLable setText:[delegate.languageDict objectForKey:@"Username"]];
            
            UILabel * usernameLable = [[[UILabel alloc]init]autorelease];
            [usernameLable setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_name"]];
            [usernameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [usernameLable setTextAlignment:NSTextAlignmentLeft];
            [usernameLable setTextColor:headercolor];
            [usernameLable setFrame:CGRectMake(15, 32, delegate.windowWidth-30 , 30)];
            [usernameLable setBackgroundColor:clearcolor];
            [contentView addSubview:usernameLable];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [usernameLable setTextAlignment:NSTextAlignmentRight];
            }

        }else if(indexPath.row==2){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            
            [nameLable setText:[[delegate.languageDict objectForKey:@"changepassword"] uppercaseString]];

            UILabel * changePasswordlbl = [[[UILabel alloc]init]autorelease];
            [changePasswordlbl setText:@"**********"];
            [changePasswordlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [changePasswordlbl setTextAlignment:NSTextAlignmentLeft];
            [changePasswordlbl setTextColor:headercolor];
            [changePasswordlbl setFrame:CGRectMake(15, 32, delegate.windowWidth-30 , 30)];
            [changePasswordlbl setBackgroundColor:clearcolor];
            [contentView addSubview:changePasswordlbl];

            UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
            [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
            [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 25, 20, 20)];
            [contentView addSubview:arrowImg];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [changePasswordlbl setTextAlignment:NSTextAlignmentRight];
                [changePasswordlbl setFrame:CGRectMake(10, 32, delegate.windowWidth-20 , 30)];
                [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [arrowImg setFrame:CGRectMake(10, 25, 20, 20)];
            }
        }else if(indexPath.row==3){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            
            [nameLable setText:[[delegate.languageDict objectForKey:@"location"] uppercaseString]];
            
            UILabel * locationlbl = [[[UILabel alloc]init]autorelease];
            
            if(![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"location"] isEqualToString:@"0"] && ![[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_location"] isEqualToString:@""]){
                if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"] isEqualToString:@"true"]){
                    [locationlbl setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_location"]];
                }else{
                    [locationlbl setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"location"]];
                }
                [locationlbl setTextColor:headercolor];
            }else{
                [locationlbl setText:[delegate.languageDict valueForKey:@"set_your_location"]];
                [locationlbl setTextColor:ThirdryTextColor];
            }
            [locationlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [locationlbl setTextAlignment:NSTextAlignmentLeft];
            [locationlbl setFrame:CGRectMake(15, 32, delegate.windowWidth-30 , 30)];
            [locationlbl setBackgroundColor:clearcolor];
            [contentView addSubview:locationlbl];
            
            UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
            [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
            [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 25, 20, 20)];
            [contentView addSubview:arrowImg];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [locationlbl setTextAlignment:NSTextAlignmentRight];
                [locationlbl setFrame:CGRectMake(10, 32, delegate.windowWidth-20 , 30)];
                [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [arrowImg setFrame:CGRectMake(10, 25, 20, 20)];
            }
            
        }
    }
    else if(indexPath.section==2){
      if ([[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"bank_account_number"]  isEqual: @""]){
            
            [contentView setFrame:CGRectMake(0, 3.5, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            UILabel * nameLable = [[[UILabel alloc]init]autorelease];
       
            [nameLable setText:[delegate.languageDict objectForKey:@"ad_bank_ac"]];

            [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
            [nameLable setTextAlignment:NSTextAlignmentLeft];
            [nameLable setTextColor:headercolor];
            [nameLable setFrame:CGRectMake(15,30,delegate.windowWidth-30,30)];
            [nameLable setBackgroundColor:clearcolor];
            [contentView addSubview:nameLable];
            
          UILabel * banktxt = [[[UILabel alloc] init] autorelease];
          [banktxt setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
          [banktxt setText:[delegate.languageDict objectForKey:@"Bank_AC"]];
          [banktxt setTextColor:SecondaryTextColor];
          [banktxt setFrame:CGRectMake(15,10,banktxt.intrinsicContentSize.width,25)];
          [contentView addSubview:banktxt];
          
            UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
            [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
            [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 20, 20, 20)];
            [contentView addSubview:arrowImg];
          
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [nameLable setTextAlignment:NSTextAlignmentRight];
            [banktxt setTextAlignment:NSTextAlignmentRight];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            [arrowImg setFrame:CGRectMake(10, 15, 20, 20)];
        }
            

      }else{


            [contentView setFrame:CGRectMake(0, 3.5, delegate.windowWidth, 80)];
            [contentView setBackgroundColor:whitecolor];
            UILabel * nameLable = [[[UILabel alloc]init]autorelease];
            [nameLable setText:[delegate.languageDict objectForKey:@"Bank_AC"]];
            [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
            [nameLable setTextAlignment:NSTextAlignmentLeft];
            [nameLable setTextColor:SecondaryTextColor];
            [nameLable setFrame:CGRectMake(15,10,delegate.windowWidth-30,20)];
            [nameLable setBackgroundColor:clearcolor];
            [contentView addSubview:nameLable];

            UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
            [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
            [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentView addSubview:arrowImg];
          
          
          
          NSMutableString *res = [NSMutableString stringWithString:[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"bank_account_number"]];
          
          NSString *result = @"";
             
          for(int i=0;i<res.length;i++){

               if(i>2 && i<res.length-4) {
                   result=[result stringByAppendingString:@"*"];
               }else{
                   result = [result stringByAppendingFormat:@"%c",[res characterAtIndex:(i)]];
                   
               }
              }
          
          
          UILabel * banktxt = [[[UILabel alloc] init] autorelease];
          [banktxt setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
          [banktxt setText:[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"bank_account_name"]];
          [banktxt setTextColor:headercolor];
          [banktxt setFrame:CGRectMake(20,40,banktxt.intrinsicContentSize.width,30)];
          [contentView addSubview:banktxt];
          
          UILabel * secutxt = [[[UILabel alloc] init] autorelease];
          [secutxt setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
          [secutxt setText:result];
          [secutxt setTextColor:headercolor];
          [secutxt setFrame:CGRectMake(banktxt.frame.size.width+30,40,secutxt.intrinsicContentSize.width,30)];
          [secutxt setLineBreakMode:NSLineBreakByWordWrapping];
          secutxt.numberOfLines = 2;
          [contentView addSubview:secutxt];
     
          
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [nameLable setTextAlignment:NSTextAlignmentRight];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            [arrowImg setFrame:CGRectMake(10, 15, 20, 20)];

            NSString*bankacno = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"bank_account_number"];
            
            [nameLable setText:[delegate.languageDict objectForKey:@"Bank_AC"]];
            [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [nameLable setTextAlignment:NSTextAlignmentLeft];
            [nameLable setTextColor:headercolor];
            [nameLable setFrame:CGRectMake(30,40,delegate.windowWidth-30,20)];
            [nameLable setBackgroundColor:clearcolor];
            [contentView addSubview:nameLable];
        }
      }
               
    }else if(indexPath.section==3){
        
        [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
        [contentView setBackgroundColor:whitecolor];

        UILabel * nameLable = [[[UILabel alloc]init]autorelease];
        [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [nameLable setTextAlignment:NSTextAlignmentLeft];
        [nameLable setTextColor:SecondaryTextColor];
        [nameLable setFrame:CGRectMake(15,8,delegate.windowWidth-30,25)];
        [nameLable setBackgroundColor:clearcolor];

        UILabel * verifiedlbl = [[[UILabel alloc]init]autorelease];
        [verifiedlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [verifiedlbl setTextAlignment:NSTextAlignmentRight];
        
        [verifiedlbl setBackgroundColor:[UIColor clearColor]];
        
        UIImageView *emailCheckicon = [[[UIImageView alloc] init] autorelease];
        [emailCheckicon setImage:[UIImage imageNamed:@"tick-green.png"]];
        [emailCheckicon setContentMode:UIViewContentModeScaleAspectFit];
        
        if(indexPath.row==0){
            
            [nameLable setText:[[delegate.languageDict objectForKey:@"Email"] uppercaseString]];
            [contentView addSubview:nameLable];

            UILabel * emailLable = [[[UILabel alloc]init]autorelease];
            [emailLable setText:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"email"]];
            [emailLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [emailLable setTextAlignment:NSTextAlignmentLeft];
            [emailLable setTextColor:headercolor];
            [emailLable setFrame:CGRectMake(15, 32, delegate.windowWidth-30 , 30)];
            [emailLable setBackgroundColor:clearcolor];
            [contentView addSubview:emailLable];

            if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"email_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                [emailCheckicon setImage:[UIImage imageNamed:@"tick-green.png"]];
                [verifiedlbl setText:[delegate.languageDict objectForKey:@"verified"]];
            }else{
                [emailCheckicon setImage:[UIImage imageNamed:@"cancel-1.png"]];
                [verifiedlbl setText:[delegate.languageDict objectForKey:@"unverified"]];
                [verifiedlbl setTextColor:headercolor];
            }
            [verifiedlbl setTextColor:AppTextColor];
            [contentView addSubview:verifiedlbl];
            [contentView addSubview:emailCheckicon];
            [verifiedlbl setFrame:CGRectMake(delegate.windowWidth-verifiedlbl.intrinsicContentSize.width-20, 8, verifiedlbl.intrinsicContentSize.width, 25)];
            
            [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x-20, 12, 15, 15)];

            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [emailLable setTextAlignment:NSTextAlignmentRight];
                [verifiedlbl setTextAlignment:NSTextAlignmentLeft];
                [verifiedlbl setFrame:CGRectMake(15,5, verifiedlbl.intrinsicContentSize.width, 30)];
                [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x+verifiedlbl.intrinsicContentSize.width+10, 12, 15, 15)];
            }

        }else if(indexPath.row==1){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            
            [nameLable setText:[[delegate.languageDict objectForKey:@"Phone"] uppercaseString]];
            [contentView addSubview:nameLable];
            
            UILabel * ccLable = [[[UILabel alloc]init]autorelease];
            [ccLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [ccLable setTextAlignment:NSTextAlignmentLeft];
            [ccLable setTextColor:headercolor];
            [ccLable setFrame:CGRectMake(15, 32, delegate.windowWidth-30, 30)];
            [ccLable setBackgroundColor:clearcolor];
            [ccLable setNumberOfLines:0];
            [ccLable setLineBreakMode:NSLineBreakByWordWrapping];


            

            if(editFlag && ![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"] && ![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@""]){
                [ccLable setText:[NSString stringWithFormat:@"%@",[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]]];
                [verifiedlbl setText:[delegate.languageDict objectForKey:@"verified"]];
                [emailCheckicon setImage:[UIImage imageNamed:@"tick-green.png"]];

                [contentView addSubview:ccLable];

            }else if([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
                [emailCheckicon setImage:[UIImage imageNamed:@"cancel-1.png"]];

                [ccLable setText:[delegate.languageDict objectForKey:@"give_your_mobile_number"]];
                [contentView addSubview:ccLable];
                [verifiedlbl setText:[delegate.languageDict objectForKey:@"unverified"]];
                [verifiedlbl setTextColor:headercolor];

            }
            else if(!editFlag && ![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
                [ccLable setText:[NSString stringWithFormat:@"%@",[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]]];
                [verifiedlbl setText:[delegate.languageDict objectForKey:@"verified"]];
                [contentView addSubview:ccLable];
            }else if(editFlag){
                [contentView addSubview:ccLable];
            }
            
            [verifiedlbl setFrame:CGRectMake(delegate.windowWidth-verifiedlbl.intrinsicContentSize.width-20, 8, verifiedlbl.intrinsicContentSize.width, 25)];

            [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x-20, 12, 15, 15)];

            [contentView addSubview:verifiedlbl];
            [verifiedlbl setTextColor:AppTextColor];
            [contentView addSubview:emailCheckicon];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [ccLable setTextAlignment:NSTextAlignmentRight];
                [verifiedlbl setTextAlignment:NSTextAlignmentCenter];
                [verifiedlbl setTextColor:AppTextColor];
                [verifiedlbl setFrame:CGRectMake(15,5, verifiedlbl.intrinsicContentSize.width, 30)];
                [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x+verifiedlbl.intrinsicContentSize.width+10, 12, 15, 15)];
            }
            
          //  [self changeMobShowhide];
            
        }else if(indexPath.row==2){
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
            [contentView setBackgroundColor:whitecolor];
            UILabel * facebooklbl = [[[UILabel alloc]init]autorelease];
            
            if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"fb_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth,50)];
                [nameLable setText: [[delegate.languageDict objectForKey:@"facebook"] uppercaseString]];
                [nameLable setFrame:CGRectMake(15,10,delegate.windowWidth-30,30)];
                [nameLable setTextColor:headercolor];
                [contentView addSubview:nameLable];
                

                [emailCheckicon setImage:[UIImage imageNamed:@"tick-green.png"]];

                [verifiedlbl setText:[delegate.languageDict objectForKey:@"verified"]];
                [verifiedlbl setTextColor:AppTextColor];
                
                //65
            }else{
                [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 70)];
                [nameLable setText:[[delegate.languageDict objectForKey:@"facebook"] uppercaseString]];
                [contentView addSubview:nameLable];

                [facebooklbl setText:[delegate.languageDict objectForKey:@"link_your_account"]];
                [facebooklbl setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
                [facebooklbl setTextAlignment:NSTextAlignmentLeft];
                [facebooklbl setTextColor:headercolor];
//                [facebooklbl setFrame:CGRectMake(15, 20, delegate.windowWidth-120, 30)];
                [facebooklbl setBackgroundColor:clearcolor];
                [contentView addSubview:facebooklbl];
                [emailCheckicon setImage:[UIImage imageNamed:@"cancel-1.png"]];

                [verifiedlbl setText:[delegate.languageDict objectForKey:@"unverified"]];
                [verifiedlbl setTextColor:headercolor];

                [nameLable setFrame:CGRectMake(15,8,delegate.windowWidth-30,25)];
                [facebooklbl setFrame:CGRectMake(15, 32, delegate.windowWidth-30, 30)];
            }
            [verifiedlbl setFrame:CGRectMake(delegate.windowWidth-verifiedlbl.intrinsicContentSize.width-20, 8, verifiedlbl.intrinsicContentSize.width, 25)];
            [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x-20, 12, 15, 15)];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [verifiedlbl setTextAlignment:NSTextAlignmentLeft];
                [facebooklbl setFrame:CGRectMake(delegate.windowWidth-facebooklbl.intrinsicContentSize.width-15,25, facebooklbl.intrinsicContentSize.width, 30)];

                [verifiedlbl setFrame:CGRectMake(15,5, verifiedlbl.intrinsicContentSize.width, 30)];
                [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x+verifiedlbl.intrinsicContentSize.width+10, 12, 15, 15)];
                if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"fb_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                    [verifiedlbl setFrame:CGRectMake(15, 5, verifiedlbl.intrinsicContentSize.width , 30)];
                    [facebooklbl setFrame:CGRectMake(15,20, delegate.windowWidth-120, 30)];
                    [emailCheckicon setFrame:CGRectMake(verifiedlbl.frame.origin.x+verifiedlbl.intrinsicContentSize.width+10, 12, 15, 15)];
                }
            }
            [contentView addSubview:verifiedlbl];
            [contentView addSubview:emailCheckicon];
        }
        else if(indexPath.row==3){
            
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth,70)];
            [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
            [nameLable setText:[[delegate.languageDict objectForKey:@"Allow calls"] uppercaseString]];
            [contentView addSubview:nameLable];
            [contentView setBackgroundColor:whitecolor];
            
            UILabel * allowCalls = [[[UILabel alloc]init]autorelease];
            [allowCalls setText:[delegate.languageDict objectForKey:@"language"]];
            [allowCalls setText:[delegate.languageDict objectForKey:@"Allow user to call you"]];

            [allowCalls setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [allowCalls setTextAlignment:NSTextAlignmentLeft];
            [allowCalls setTextColor:headercolor];
            [allowCalls setFrame:CGRectMake(15,32,delegate.windowWidth-30,30)];
            [allowCalls setBackgroundColor:clearcolor];
            [contentView addSubview:allowCalls];
            

            
            UISwitch * switchObj = [UISwitch new];
            [switchObj addTarget: self action: @selector(allowCallSwitch:) forControlEvents: UIControlEventValueChanged];
            [switchObj setOnTintColor:AppThemeColor];
            [contentView addSubview:switchObj];
            [switchObj setFrame:CGRectMake(delegate.windowWidth-68,20,40,25)];
            if([self isEmpty:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]]){
                [switchObj setOn:NO];
                allowCallsflag = NO;
            }else{
                if ([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"show_mobile_no"] uppercaseString] isEqualToString:@"TRUE"]){
                    [switchObj setOn:YES];
                    allowCallsflag = YES;
                }else{
                    [switchObj setOn:NO];
                    allowCallsflag = NO;
                }
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [allowCalls setTextAlignment:NSTextAlignmentRight];
                [switchObj setFrame:CGRectMake(10, 20, 40, 25)];
            }
        }
        else if(indexPath.row==4){
            
            [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 50)];
            [contentView setBackgroundColor:whitecolor];
            UILabel * nameLable = [[[UILabel alloc]init]autorelease];
            [nameLable setText:[delegate.languageDict objectForKey:@"language"]];
            [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [nameLable setTextAlignment:NSTextAlignmentLeft];
            [nameLable setTextColor:headercolor];
            [nameLable setFrame:CGRectMake(15,10,delegate.windowWidth-30,30)];
            [nameLable setBackgroundColor:clearcolor];
            [contentView addSubview:nameLable];
            
            UILabel * languagelbl = [[[UILabel alloc]init]autorelease];
            [languagelbl setText:[[NSUserDefaults standardUserDefaults] objectForKey:@"language"]];
            [languagelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
            [languagelbl setTextAlignment:NSTextAlignmentRight];
            [languagelbl setTextColor:CommentDaysTextColor];
            [languagelbl setFrame:CGRectMake(delegate.windowWidth/2, 10, (delegate.windowWidth/2)-40 , 30)];
            [languagelbl setBackgroundColor:clearcolor];
            [contentView addSubview:languagelbl];
            
            UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
            [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
            [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentView addSubview:arrowImg];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameLable setTextAlignment:NSTextAlignmentRight];
                [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [arrowImg setFrame:CGRectMake(10, 15, 20, 20)];
                [languagelbl setFrame:CGRectMake(50, 10, (delegate.windowWidth/2)-40 , 30)];
                [languagelbl setTextAlignment:NSTextAlignmentLeft];
            }
        }
    }
    else if(indexPath.section==4){
        [contentView setFrame:CGRectMake(0, 1, delegate.windowWidth, 50)];
        [contentView setBackgroundColor:whitecolor];
        UILabel * nameLable = [[[UILabel alloc]init]autorelease];
        [nameLable setText:[delegate.languageDict objectForKey:@"logout"]];
        [nameLable setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
        [nameLable setTextAlignment:NSTextAlignmentLeft];
        [nameLable setTextColor:CommentDaysTextColor];
        [nameLable setFrame:CGRectMake(15,10,delegate.windowWidth-30,30)];
        [nameLable setBackgroundColor:clearcolor];
        [contentView addSubview:nameLable];
        
        
        UIImageView *logoutImg = [[[UIImageView alloc] init] autorelease];
        [logoutImg setImage:[UIImage imageNamed:@"logout.png"]];
        [logoutImg setContentMode:UIViewContentModeScaleAspectFit];
        [logoutImg setFrame:CGRectMake(delegate.windowWidth-40, 10, 30, 30)];
//        logoutImg.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
        [contentView addSubview:logoutImg];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [nameLable setTextAlignment:NSTextAlignmentRight];
            [logoutImg setFrame:CGRectMake(10, 10, 30, 30)];
        }
    }
    
    [cell.contentView addSubview:contentView];
    [cell.contentView setBackgroundColor:clearcolor];
    [cell setBackgroundColor:clearcolor];
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.section==0){
        if(indexPath.row==0){


            
            UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {

                // Cancel button tappped.
                [self dismissViewControllerAnimated:YES completion:^{
                }];
            }]];
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"gallery"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {

                [self.view endEditing:YES];
                [self pickPhoto];
            }]];
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"camera"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {

                [self.view endEditing:YES];
                [self takePhoto];
//                EditProfileImagePage * editProfileImagePageObj = [[EditProfileImagePage alloc]initWithNibName:@"EditProfileImagePage" bundle:nil];
//                [self.navigationController pushViewController:editProfileImagePageObj animated:YES];
//                [editProfileImagePageObj release];
                [galleryView setHidden:YES];
            }]];
            // Present action sheet.
            [self presentViewController:actionSheet animated:YES completion:nil];
            
        }
    }else if(indexPath.section==1){
        if(indexPath.row==0){
            
        }else if(indexPath.row==1){
            
        }else if(indexPath.row==2){
            [self changePassword];
        }else if(indexPath.row==3){
            [self changeLocation];
        }
    }else if(indexPath.section==2){
        PaymentInfoPage * stripeInfo = [[PaymentInfoPage alloc]initWithNibName:@"PaymentInfoPage" bundle:nil];
        //add
        [stripeInfo redirecttoCheckouts:@"paymentinfo"];

        stripeInfo.razorDict = [delegate.UserDetailArray objectAtIndex:0];
        stripeInfo.delegate = self;
        [self.navigationController pushViewController:stripeInfo animated:YES];
    } 
    
    else if(indexPath.section==3){
        if(indexPath.row==0){
            
        }else if(indexPath.row==1){
            [self editMobNumber];
        }else if(indexPath.row==2){
//            [self getFaceBookVerfied];

            if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"fb_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                
            }else{
                [self getFaceBookVerfied];
            }
        }else if(indexPath.row==4){
            [self changeLanguage];
        }
    }else if(indexPath.section==4){
        [self SignOutDesigns];
    }
}


#pragma mark - TextField Delegate
-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return NO;
}

-(void)textFieldDidBeginEditing:(UITextField *)textField{
    actifText = textField;
}

-(void)textFieldDidEndEditing:(UITextField *)textField
{
    actifText = nil;
    //tag 501 for name
    if(textField.tag==501){
        [[delegate.userDetailTempArray objectAtIndex:0] setObject:textField.text forKey:@"full_name"];
    }
    //tag 502 for Phone
    if (textField.tag==502){
        [[delegate.userDetailTempArray objectAtIndex:0] setObject:textField.text forKey:@"mobile_no"];
    }
    if (textField.tag==503)
    {
        [[delegate.userDetailTempArray objectAtIndex:0] setObject:textField.text forKey:@"country_code"];
        
    }
}


- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range
                                                                   withString:string];
    
    if (textField.tag==502)
    {
        showChange=YES;
        //[self changeMobShowhide];
    }
    if(textField.tag==501){
            return resultText.length <= 30;
    }
    else{
        return resultText.length <= 50;
    }
}
#pragma mark show/hide keyboard
/*-(void) keyboardWillShow:(NSNotification *)note
{
    CGRect keyboardBounds;
    [[note.userInfo valueForKey:UIKeyboardFrameBeginUserInfoKey] getValue: &keyboardBounds];
    // Detect orientation
    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
    CGRect frame= CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-115);
    
    // Start animation
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3f];
    
    // Reduce size of the Table view
    if (orientation == UIInterfaceOrientationPortrait || orientation == UIInterfaceOrientationPortraitUpsideDown){
        frame.size.height -= keyboardBounds.size.height;
        frame.size.height = frame.size.height+64;
    }
    else
        frame.size.height -= keyboardBounds.size.width;
    
    
    // Scroll the table view to see the TextField just above the keyboard
    if(actifText.tag==503){

    }
    else if (actifText)
    {
        // Apply new size of table view
        editProfileTableview.frame = frame;
        CGRect textFieldRect = [editProfileTableview convertRect:actifText.bounds fromView:actifText];
        [editProfileTableview scrollRectToVisible:textFieldRect animated:NO];
    }
    
    [UIView commitAnimations];
}


-(void) keyboardWillHide:(NSNotification *)note
{
    CGRect keyboardBounds;
    [[note.userInfo valueForKey:UIKeyboardFrameBeginUserInfoKey] getValue: &keyboardBounds];
    
    // Detect orientation
    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
    CGRect frame = editProfileTableview.frame;
    
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3f];
    
    // Increase size of the Table view
    if (orientation == UIInterfaceOrientationPortrait || orientation == UIInterfaceOrientationPortraitUpsideDown){
        frame.size.height += keyboardBounds.size.height;
        frame.size.height = frame.size.height-64;
    }
    else
        frame.size.height += keyboardBounds.size.width;
    
    if(actifText.tag==503){
        
    }
    else if (actifText)
    {
    // Apply new size of table view
    editProfileTableview.frame = frame;
    }
    [UIView commitAnimations];
}*/

-(void) keyboardWillShow:(NSNotification *)note
{
    NSDictionary *userInfo = [note userInfo];
    NSValue *keyboardBoundsValue = [userInfo objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGFloat keyboardHeight = [keyboardBoundsValue CGRectValue].size.height;
    UIEdgeInsets insets = [editProfileTableview contentInset];
    [editProfileTableview setContentInset:UIEdgeInsetsMake(insets.top, insets.left, keyboardHeight, insets.right)];
    [UIView commitAnimations];
    
}

-(void) keyboardWillHide:(NSNotification *)note
{
    UIEdgeInsets insets = [editProfileTableview contentInset];
    [editProfileTableview setContentInset:UIEdgeInsetsMake(insets.top, insets.left, 0., insets.right)];
    [UIView commitAnimations];
}


#pragma mark mobile number end

-(void)doneWithNumberPad
{
    UITextField * ctf = (UITextField*)[self.view viewWithTag:503];
    UITextField * ptf = (UITextField*)[self.view viewWithTag:502];

    [ctf resignFirstResponder];
    [ptf resignFirstResponder];

    [self.view endEditing:YES];
    [self.popup endEditing:YES];
}

#pragma mark - show / hide Change button
-(void) changeMobShowhide{
    UIButton *dummyButton = (UIButton*)[self.view viewWithTag:200];
    //    if(showChange){
    
    if(editFlag){
        [dummyButton setHidden:NO];
    }if(editFlag && ![[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
        [dummyButton setHidden:NO];
    }
    else if([[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] isEqualToString:@"0"]){
        [dummyButton setHidden:NO];
    }
    else{
        [dummyButton setHidden:YES];
    }
    
}
#pragma mark - show / hide Change button
-(void) changeeditShowhide{
    UIButton *dummyButton = (UIButton*)[self.view viewWithTag:201];
    if(editFlag){
        [dummyButton setHidden:NO];
    }else{
        [dummyButton setHidden:YES];
    }
    
}

#pragma mark - redirection

#pragma mark signout
-(void)SignOutDesigns
{
    [self.view endEditing:YES];
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:[delegate.languageDict objectForKey:@"reallySignOut"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    
    
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];

}

#pragma mark change password

-(void) changePassword
{
    [self.view endEditing:YES];

    ChangePassword * changePasswordPageObj = [[ChangePassword alloc]initWithNibName:@"ChangePassword" bundle:nil];
    [self.navigationController pushViewController:changePasswordPageObj animated:YES];
    [changePasswordPageObj release];
}
#pragma mark change language

-(void) changeLanguage
{
    [self.view endEditing:YES];
    
    LanguagePage * languagePageObj = [[LanguagePage alloc]initWithNibName:@"LanguagePage" bundle:nil];
    [self.navigationController pushViewController:languagePageObj animated:YES];
    [languagePageObj release];
}


#pragma mark change language

-(void) changeLocation
{
    [self.view endEditing:YES];
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [delegate.languageDict valueForKey:@"alert"];
        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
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
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else{
    PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
    mapViewObj.view_from = @"profile";
    mapViewObj.delegate = self;
    [self.navigationController pushViewController:mapViewObj animated:NO];
    [mapViewObj release];
    }
}
- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    NSLog(@"address %@",address);
    [editProfileTableview reloadData];
}


#pragma mark - mobile number actions
-(void) changeMobNumber{
    [self.view endEditing:YES];
    NSLog(@"%@",delegate.userDetailTempArray);
    UITextField *mobileTxt = (UITextField *)[self.popup viewWithTag:502];
    // [self performSelectorOnMainThread:@selector(startsaveLoading) withObject:nil waitUntilDone:YES];
    if ([[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country_code"]&&![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country_code"]isEqualToString:@""]&&[mobileTxt.text length]!=0)
    {
        [self cancelBtnTapped];
        [self performSelectorOnMainThread:@selector(startsaveLoading) withObject:nil waitUntilDone:YES];
        [self getOtp];
        
    }
    else if([mobileTxt.text length]==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter the Mobile number"]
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
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please Enter the Country code"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];

    }
   // [self getOtp];
}
#pragma mark - mobile number actions
-(void) editMobNumber{
    
    [self.view endEditing:YES];
    FUIAuth *authUI = [FUIAuth defaultAuthUI];
    authUI.delegate = self; // delegate should be retained by you!
    FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
    authUI.providers = @[phoneProvider];
    //    [editProfileImagePageObj setModalPresentationStyle:UIModalPresentationOverFullScreen]
    [phoneProvider setAccessibilityViewIsModal:true];
    [phoneProvider signInWithPresentingViewController:self.view.window.rootViewController phoneNumber:nil];
    
}
- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult error:(NSError *)error {
    if (error == nil) {
        NSString *Mynumber;
        //NSString *phone;
       
        Mynumber = authDataResult.user.phoneNumber;
        [[delegate.userDetailTempArray objectAtIndex:0] setObject:authDataResult.user.phoneNumber forKey:@"mobile_no"];
        [editProfileTableview reloadData];
        NSLog(@"%@number",authDataResult.user.phoneNumber);
    }
    NSLog(@"Error 1 %@",error.localizedDescription);
    
}

- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult URL:(NSURL *)url error:(NSError *)error{
    NSLog(@"Error 2 %@",error.localizedDescription);
    
}
-(void)authUI:(FUIAuth *)authUI didFinishOperation:(FUIAccountSettingsOperationType)operation error:(NSError *)error
{
    NSLog(@"Error 3 %@",error.localizedDescription);
}


-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear: animated];
}

#pragma mark - AKFViewControllerDelegate;




#pragma mark - Helper Methods
- (void)_presentWithSegueIdentifier:(NSString *)segueIdentifier animated:(BOOL)animated{
    if (animated){
        [self performSegueWithIdentifier:segueIdentifier sender:nil];
    }else{
        [UIView performWithoutAnimation:^{
            [self performSegueWithIdentifier:segueIdentifier sender:nil];
        }];
    }
}

#pragma mark - facebook Verifi

-(void)getFaceBookVerfied
{
    [self.view endEditing:YES];

    delegate.facebookflag=YES;
    NSHTTPCookie *cookie;
    NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
    for (cookie in [storage cookies])
    {
        NSString* domainName = [cookie domain];
        NSRange domainRange = [domainName rangeOfString:@"facebook"];
        if(domainRange.length > 0)
        {
            [storage deleteCookie:cookie];
        }
    }
    [self facebookOpenSession];
}

- (void)facebookOpenSession
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    NSArray *permissions = [[NSArray alloc] initWithObjects:@"public_profile", @"email",nil];
//@"user_birthday",@"basic_info",@"user_location",@"user_likes",@"email",@"public_profile",@"user_hometown",@"user_about_me",nil
//    NSArray *permissions = [[NSArray alloc] initWithObjects:@"",nil];
    FBSDKLoginManager *login = [[FBSDKLoginManager alloc] init];
    [login logOut];

    [login logInWithPermissions:permissions fromViewController:self.view.window.rootViewController handler:^(FBSDKLoginManagerLoginResult *result, NSError *error){
        if (error) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
        } else if (result.isCancelled) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
        } else {
            if ([result.grantedPermissions containsObject:@"email"])
            {
//                [[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
//                                                   parameters:@{@"fields": @"picture, email,name,first_name,last_name"}]
//                 startWithCompletionHandler:^(FBSDKGraphRequestConnection *connection, id result, NSError *error) {
                
                
                FBSDKGraphRequest * graphRequest =[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
                                                                                    parameters:@{@"fields": @"picture, email,name,first_name,last_name"} ];
                FBSDKGraphRequestConnection *connection = [[FBSDKGraphRequestConnection alloc] init];

                
                [connection addRequest:graphRequest completion:^(id<FBSDKGraphRequestConnecting>  _Nullable connection, id  _Nullable result, NSError * _Nullable error) {

                     if (!error) {
                         NSLog(@"result:%@",result);
                         [[delegate.userDetailTempArray objectAtIndex:0] setObject:[result objectForKey:@"id"] forKey:@"facebook_id"];
                         [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"true" forKey:@"fb_verify"];
                         [fbVerifyArray replaceObjectAtIndex:0 withObject:[result objectForKey:@"id"]];
                         [fbVerifyArray replaceObjectAtIndex:1 withObject:[result objectForKey:@"first_name"]];
                         [fbVerifyArray replaceObjectAtIndex:2 withObject:[result objectForKey:@"last_name"]];
                         if ([result objectForKey:@"email"]!=NULL)
                         {
                             [fbVerifyArray replaceObjectAtIndex:3 withObject:[result objectForKey:@"email"]];
                         }
                         [fbVerifyArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"https://www.facebook.com/app_scoped_user_id/%@",[result objectForKey:@"email"]]];
                         
                         NSLog(@"fbVerifyArray:%@",fbVerifyArray);
                         [self verifyFaceBookid];
                     }
                     else{
                     }
                     [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                 }];
            }
            else
            {
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                             message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"FBPermissionError"]]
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
    }];
    
    
    
    
    
    
    
    
    
}


#pragma mark Profile Popup

-(void) ShowMorePopup{
    [self.view endEditing:YES];
    
    [galleryView setHidden:NO];
    
    galleryView.alpha = 0.0;
    [UIView animateWithDuration:1.0
                     animations:^{
                         galleryView.alpha = 1.0;
                     }
                     completion:^(BOOL finished){
                     }];
}
-(void) ShowOTPPopup{
    [OTPView setHidden:NO];
}
- (IBAction)saveBtnTapped:(id)sender {
    [self.view endEditing:YES];

    
    if ([[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"full_name"] isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[NSString stringWithFormat:@"Name %@",[delegate.languageDict objectForKey:@"Should not be Empty, Please Enter some text"]]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        alertShow = false;

                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
      
    }
    else{
        
        [self performSelectorOnMainThread:@selector(startsaveLoading) withObject:nil waitUntilDone:YES];
        fbVerifyBtn=NO;
        [self uploadfunction];
        
    }
    

   
}

- (IBAction)cameraBtnTapped:(id)sender {
    [self.view endEditing:YES];

    EditProfileImagePage * editProfileImagePageObj = [[EditProfileImagePage alloc]initWithNibName:@"EditProfileImagePage" bundle:nil];
    [self.navigationController pushViewController:editProfileImagePageObj animated:YES];
    [editProfileImagePageObj release];
    [galleryView setHidden:YES];
}

- (IBAction)closeOTPView:(id)sender {
//    showChange=NO;
//    [self changeMobShowhide];
//    [OTPView setHidden:YES];
}

- (IBAction)closeGalleryView:(id)sender {
    [galleryView setHidden:YES];
}

- (IBAction)OTPBtnTapped:(id)sender {
    [OTPBtn setEnabled:NO];
    [self confirmOtp];
}

- (IBAction)galleryBtnTapped:(id)sender {
    [self.view endEditing:YES];
    [galleryView setHidden:YES];
    [self pickPhoto];
}
-(void) pickPhoto
{
    UIImagePickerController *picker ;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary])
    {
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    }
    else
    {
        picker.sourceType = UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    picker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:picker animated:YES completion:nil];
}
-(void) takePhoto {
    UIImagePickerController *picker;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        picker.sourceType = UIImagePickerControllerSourceTypeCamera;
    } else {
        // Handle the case where the camera is not available
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Camera Not Available"
                                                                       message:@"Your device does not support camera functionality."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK"
                                                           style:UIAlertActionStyleDefault
                                                         handler:nil];
        [alert addAction:okAction];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    
    picker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:picker animated:YES completion:nil];
}
//- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
//    UIImage *image = (UIImage *)[info objectForKey:UIImagePickerControllerOriginalImage];
//
//    if (image) {
//        // Ensure userDetailTempArray has mutable dictionaries
//        NSMutableDictionary *userDetails = [[delegate.userDetailTempArray objectAtIndex:0] mutableCopy];
//        [userDetails setObject:image forKey:@"user_img"];
//
//        // Replace the object in the array
//        [delegate.userDetailTempArray replaceObjectAtIndex:0 withObject:userDetails];
//    }
//
//    [self dismissViewControllerAnimated:YES completion:^{
//        [editProfileTableview reloadData];
//    }];
//}

-(void) imagePickerController:(UIImagePickerController *)picker    didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    
    UIImage *image;
    image=(UIImage *)[info valueForKey:UIImagePickerControllerOriginalImage];
    [[delegate.userDetailTempArray objectAtIndex:0] setObject:image forKey:@"user_img"];
    [self dismissViewControllerAnimated:YES completion:^{
        
        [editProfileTableview reloadData];
    }];

}
- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}


-(void)allowCallSwitch:(id) sender
{
    if([self isEmpty:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]]){
        if (!alertShow){
        allowCallsflag = NO;
        [sender setOn:FALSE];
        alertShow = true;
            
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                         message:[delegate.languageDict objectForKey:@"Enter your phone number"]
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                            alertShow = false;
                                            
                                        }];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
   
        }
    }else{
        
    BOOL state = [sender isOn];
    NSString *rez = state == YES ? @"YES" : @"NO";
    
    if ([rez isEqualToString:@"YES"])
    {
        allowCallsflag = YES;
    }
    else
    {
        allowCallsflag = NO;

    }
    }
}

-(BOOL)isEmpty:(NSString *)str{
    if([str isKindOfClass:[NSNull class]] || [str isEqualToString:@""]||[str isEqualToString:@"NULL"]||[str isEqualToString:@"(null)"]||str==nil || [str isEqualToString:@"<null>"]||[str isEqualToString:@"Json Error"]||[str isEqualToString:@"0"]){
        return YES;
    }
    return NO;
}

#pragma mark - upload image


-(void)uploadfunction
{
    if (![[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]isKindOfClass:[UIImage class]])
    {

        
        if ([[[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]componentsSeparatedByString:@"/"]count]>1)
        {
            [self Editprofile:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] fb_email:[fbVerifyArray objectAtIndex:3] fb_firstname:[fbVerifyArray objectAtIndex:1] fb_lastname:[fbVerifyArray objectAtIndex:2] fb_phone:[fbVerifyArray objectAtIndex:4] fb_profileurl:[fbVerifyArray objectAtIndex:5] full_name:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"full_name"] user_img:@"" facebook_id:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"facebook_id"] mobile_no:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] showMobile:@""];
        }
        else
        {
            [self Editprofile:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] fb_email:[fbVerifyArray objectAtIndex:3] fb_firstname:[fbVerifyArray objectAtIndex:1] fb_lastname:[fbVerifyArray objectAtIndex:2] fb_phone:[fbVerifyArray objectAtIndex:4] fb_profileurl:[fbVerifyArray objectAtIndex:5] full_name:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"full_name"] user_img:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"] facebook_id:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"facebook_id"] mobile_no:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"] showMobile:@""];

        }
        
//        [proxy Editprofile:apiusername :apipassword :[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] :[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"full_name"] :[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"] :[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"facebook_id"] :[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"]];

    }else{
        [self performSelectorInBackground:@selector(encodePhotoInBackground:) withObject:[self scaleAndRotateImage:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]]];
    }
}
-(void)Editprofile:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id fb_email:(NSString *)fb_email fb_firstname:(NSString *)fb_firstname fb_lastname:(NSString *)fb_lastname fb_phone:(NSString *)fb_phone fb_profileurl:(NSString *)fb_profileurl full_name:(NSString *)full_name user_img:(NSString *)user_img facebook_id:(NSString *)facebook_id mobile_no:(NSString *)mobile_no showMobile:(NSString *)showMobile{
    
    if (allowCallsflag)
    {
    showMobile = @"true";
    }
    else
    {
    showMobile = @"false";
    }
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Editprofile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate;
    
    if ([self isEmpty:fb_firstname]) {
         userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&full_name=%@&user_img=%@&facebook_id=%@&mobile_no=%@&show_mobile_no=%@&country_name=%@&city_name=%@&state_name=%@",restAuth,user_id,full_name,user_img,facebook_id,mobile_no,showMobile,[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_city"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_state"]];
    }else{
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&fb_email=%@&fb_firstname=%@&fb_lastname=%@&fb_phone=%@&fb_profileurl=%@&full_name=%@&user_img=%@&facebook_id=%@&mobile_no=%@&show_mobile_no=%@&country_name=%@&city_name=%@&state_name=%@",restAuth,user_id,fb_email,fb_firstname,fb_lastname,fb_phone,fb_profileurl,full_name,user_img,facebook_id,mobile_no,showMobile,[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_city"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_state"]];
    }
    
    NSLog(@"params %@",userUpdate);
        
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
                NSLog(@"response %@",responseDictionary);

                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            
                            if (allowCallsflag)
                            {
                                [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"true" forKey:@"show_mobile_no"];
                                
                            }
                            else
                            {
                                [[delegate.userDetailTempArray objectAtIndex:0] setObject:@"false" forKey:@"show_mobile_no"];
                            }
                            
                            if(fbVerifyBtn){
                                fbVerifyBtn=NO;
                            }else{
                                [delegate.userDetailTempArray removeAllObjects];
                                [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                                
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                             message:[delegate.languageDict objectForKey:@"Successfully Changed"]
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                                [self.navigationController popViewControllerAnimated:NO];
                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];
                                
                             
                            }
                        [editProfileTableview reloadData];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];

}
#pragma mark  Upload Img Data

- (void)encodePhotoInBackground:(UIImage*)image {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    CGFloat compression = 0.9f;
    CGFloat maxCompression = 0.1f;
    int maxFileSize = 250*500;
    NSData *imageData = UIImageJPEGRepresentation(image, compression);
    while ([imageData length] > maxFileSize && compression > maxCompression)
    {
        compression -= 0.1;
        imageData = UIImageJPEGRepresentation(image, compression);
    }
    [self performSelectorOnMainThread:@selector(saveImageData:) withObject:imageData waitUntilDone:NO];
    [pool release];
}

- (void)saveImageData:(NSData*)imageData
{
    UIImage * image = [UIImage imageWithData:imageData];
    [self uploadProfileImages:image];
}

#pragma mark uploadphoto
- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                     message:[error localizedDescription]                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
    }
}


- (void) uploadProfileImages:(UIImage *)img
{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:@"user" forKey:@"type"];
    
    NSLog(@"%@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          if(data!=nil){
                                              dispatch_async(dispatch_get_main_queue(), ^{
                                                  
                                                  NSError *parseError = nil;
                                                  NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                                  NSLog(@"%@",responseDictionary);
                                                  [[delegate.userDetailTempArray objectAtIndex:0] setObject:[[responseDictionary objectForKey:@"Image"]objectForKey:@"Name"] forKey:@"user_img"];
                                                  
                                                  [[NSUserDefaults standardUserDefaults]setObject:[[responseDictionary objectForKey:@"Image"]objectForKey:@"Name"] forKey:@"photo"];
                                                  [self uploadfunction];
                                              });
                                          }
                                      }];
    [dataTask resume];
    
}

// percentage of upload
-(void)connection:(NSURLConnection *)connection didSendBodyData:(NSInteger)bytesWritten totalBytesWritten:(NSInteger)totalBytesWritten totalBytesExpectedToWrite:(NSInteger)totalBytesExpectedToWrite{
    //        float num = totalBytesWritten;
    //        float total = totalBytesExpectedToWrite;
    //        float percent = num/total;
    //     NSLog(@"%f",percent);
}

-(void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data{
    NSString *returnString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
    dict = [returnString JSONValue];
    [[delegate.userDetailTempArray objectAtIndex:0] setObject:[[dict objectForKey:@"Image"]objectForKey:@"Name"] forKey:@"user_img"];
    [[NSUserDefaults standardUserDefaults]setObject:[[dict objectForKey:@"Image"]objectForKey:@"Name"] forKey:@"photo"];    
}

-(void)connectionDidFinishLoading:(NSURLConnection *)connection{
    [self uploadfunction];
}

-(void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error{
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(stopSaveLoading) withObject:nil waitUntilDone:YES];

    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                 message:[delegate.languageDict objectForKey:@"Image uploading failed"]                                     preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
    
  
   
   
}

#pragma mark Rotate
- (UIImage *)scaleAndRotateImage:(UIImage *)image
{
    int kMaxResolution = 640; // Or whatever
    CGImageRef imgRef = image.CGImage;
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    if (width > kMaxResolution || height > kMaxResolution)
    {
        CGFloat ratio = width/height;
        if (ratio > 1)
        {
            bounds.size.width = kMaxResolution;
            bounds.size.height = roundf(bounds.size.width / ratio);
        }
        else
        {
            bounds.size.height = kMaxResolution;
            bounds.size.width = roundf(bounds.size.height * ratio);
        }
    }
    CGFloat scaleRatio = bounds.size.width / width;
    CGSize imageSize = CGSizeMake(CGImageGetWidth(imgRef), CGImageGetHeight(imgRef));
    CGFloat boundHeight;
    UIImageOrientation orient = image.imageOrientation;
    switch(orient) {
            
        case UIImageOrientationUp: //EXIF = 1
            transform = CGAffineTransformIdentity;
            break;
            
        case UIImageOrientationUpMirrored: //EXIF = 2
            transform = CGAffineTransformMakeTranslation(imageSize.width, 0.0);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown: //EXIF = 3
            transform = CGAffineTransformMakeTranslation(imageSize.width, imageSize.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationDownMirrored: //EXIF = 4
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.height);
            transform = CGAffineTransformScale(transform, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeftMirrored: //EXIF = 5
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, imageSize.width);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeft: //EXIF = 6
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.width);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored: //EXIF = 7
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeScale(-1.0, 1.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        case UIImageOrientationRight: //EXIF = 8
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, 0.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
        default:
            [NSException raise:NSInternalInconsistencyException format:@"Invalid image orientation"];
    }
    UIGraphicsBeginImageContext(bounds.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (orient == UIImageOrientationRight || orient == UIImageOrientationLeft) {
        CGContextScaleCTM(context, -scaleRatio, scaleRatio);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, scaleRatio, -scaleRatio);
        CGContextTranslateCTM(context, 0, -height);
    }
    
    CGContextConcatCTM(context, transform);
    
    CGContextDrawImage(UIGraphicsGetCurrentContext(), CGRectMake(0, 0, width, height), imgRef);
    UIImage *imageCopy = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return imageCopy;
}

#pragma mark - memoryWarning / Dealloc
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [cameraBg release];
    [mainView release];
    [editProfileTableview release];
    [bottomView release];
    [savebtn release];
    [galleryView release];
    [hideGalleryBtn release];
    [galleryBtn release];
    [cameraBtn release];
    [OTPView release];
    [hideOTPviewBtn release];
    [OtpTextField release];
    [OTPBtn release];
    [gallerycontentView release];
    [OTPcontentView release];
    [super dealloc];
}


@end
