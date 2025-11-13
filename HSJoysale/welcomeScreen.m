//
//  welcomeScreen.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/05/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
/*
 * User login page, if not a user it show. It redirect to login and signup
 */

#import "welcomeScreen.h"
#import "AppDelegate.h"
#import "SignInFrontPage.h"
#import "SignUpPage.h"
#import "HomePage.h"
#import <GoogleSignIn/GoogleSignIn.h>
#import <Twitter/Twitter.h>
#import <Social/Social.h>
#import "objc/runtime.h"

NSString* const setCurrentIdentifier = @"setCurrentIdentifier";

@interface welcomeScreen ()<GIDSignInDelegate, GIDSignInDelegate>

@end

@implementation welcomeScreen

@synthesize accountStore;
- (void)viewDidLoad
{
    [super viewDidLoad];
    // initialize class
    //Class initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    userDetailsArray = [[NSMutableArray alloc]initWithCapacity:0];
    twitter = [[NSMutableArray alloc]initWithCapacity:0];
    [twitter addObject:@""];
    [twitter addObject:@""];
    [twitter addObject:@""];
    [twitter addObject:@""];
    defaultTwitDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    

    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    [term1 setText:@"By continuing, you agree to our"];
    [term2 setText:@"and"];
    [TAC setTitle:@"Terms and Condition" forState:UIControlStateNormal];
    [PP setTitle:@"Privacy Policy" forState:UIControlStateNormal];
    if(is_iPhoneX)
    {
    [term1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight-160,250,20)];
    [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight-140,150,20)];
    [term2 setFrame:CGRectMake(TAC.bounds.size.width+50,delegate.windowHeight-140,150,20)];
    [PP setFrame:CGRectMake(term2.bounds.size.width+60,delegate.windowHeight-140,150,20)];
    }else{
        [term1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight-140,250,20)];
        [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight-120,150,20)];
        [term2 setFrame:CGRectMake(TAC.bounds.size.width+50,delegate.windowHeight-120,150,20)];
        [PP setFrame:CGRectMake(term2.bounds.size.width+60,delegate.windowHeight-120,150,20)];
    }
    //For google
    [GIDSignInButton class];
    GIDSignIn *gidsignIn = [GIDSignIn sharedInstance];
    gidsignIn.shouldFetchBasicProfile = YES;
    gidsignIn.delegate = self;
    gidsignIn.presentingViewController = self;
    
    //Properties
    [_Mainview setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    
    [skipBtn setTitle:[delegate.languageDict objectForKey:@"skip"] forState:UIControlStateNormal];
    [loginBtn setTitle:[delegate.languageDict objectForKey:@"login"] forState:UIControlStateNormal];
    [signupBtn setTitle:[delegate.languageDict objectForKey:@"signup"] forState:UIControlStateNormal];
    //    [descriptionLabel setText:[delegate.languageDict objectForKey:@"startmaking"]];
    [loginBtn setBackgroundColor:[UIColor clearColor]];
    [signupBtn setBackgroundColor:[UIColor clearColor]];
    
    [loginBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [signupBtn setTitleColor:headercolor forState:UIControlStateNormal];
    // [loginBtn setTitleColor:whitecolor forState:UIControlStateSelected];
    // [signupBtn setTitleColor:whitecolor forState:UIControlStateSelected];
    
    [skipBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [skipBtn setTitleColor:headercolor forState:UIControlStateNormal];

    //    signupBtn.layer.cornerRadius=5;
    //    loginBtn.layer.cornerRadius=5;
    
    [loginBtn.layer setMasksToBounds:YES];
    [signupBtn.layer setMasksToBounds:YES];
    
    
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];
    
    [self settingFrame];
    if (@available(iOS 13.0, *)) {
        [self observeAppleSignInState];
//        [self setupUI];
    }
}
-(void) settingFrame
{
    float percentage = (delegate.windowHeight*1)/100;
    
    [loginBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [signupBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    if (is_iPhoneX) {
        skipBtn.frame = CGRectMake(delegate.windowWidth-55, 45, 45, 30);
    }
    
    
    // Define general attributes for the entire text
    
    //    [descriptionLabel setText:[delegate.languageDict objectForKey:@"startmaking"]];
    
    
    //    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:[delegate.languageDict objectForKey:@"startmaking"] attributes:attribs];
    
    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:[delegate.languageDict objectForKey:@"startmaking"]];
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.alignment = NSTextAlignmentCenter;
    [paragraphStyle setLineSpacing:3.0];
    [descriptionLabel setNumberOfLines:0];
    [descriptionLabel setFont:[UIFont fontWithName:appFontRegular size:18.0]];
    [elseLable setText:[delegate.languageDict objectForKey:@"or Continue with email"]];
    [elseLable setFont:[UIFont fontWithName:appFontRegular size:16.0]];
    elseLable.textColor = headercolor;
    [descriptionLabel setTextColor:headercolor];
    
    [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [[delegate.languageDict objectForKey:@"startmaking"] length])];
    
    [descriptionLabel setAttributedText:attributedText];
    
    
    
    [logoImageView setFrame:CGRectMake((delegate.windowWidth-200)/2,(percentage*15)+20,200,percentage*25)];
    [descriptionLabel  setFrame:CGRectMake(30,logoImageView.frame.size.height+logoImageView.frame.origin.y+(percentage*2)-20,delegate.windowWidth-60,percentage*13)];
    [facebookBtn setFrame:CGRectMake(20,percentage*57,delegate.windowWidth-40,40)];
    // [twitterBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
    [googlePlusBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
    // Sign In With Apple
    if (@available(iOS 13.0, *)) {
    // Sign In With Apple Button
    ASAuthorizationAppleIDButton *appleIDButton = [ASAuthorizationAppleIDButton new];

    appleIDButton.frame =  CGRectMake(20.0, (googlePlusBtn.frame.origin.y + googlePlusBtn.frame.size.height + 10),delegate.windowWidth-40, 40.0);
    CGPoint origin = CGPointMake(20.0, CGRectGetMidY(self.view.frame));
    CGRect frame = appleIDButton.frame;
    frame.origin = origin;
//    appleIDButton.frame = frame;
        
    appleIDButton.cornerRadius = 5;
    [self.view addSubview:appleIDButton];
    [appleIDButton addTarget:self action:@selector(handleAuthrization:) forControlEvents:UIControlEventTouchUpInside];
    }
    
    if (is_iPhoneX) {
        [loginBtn setFrame:CGRectMake(0,delegate.windowHeight-70,delegate.windowWidth/2, 50)];
        [signupBtn setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-70,delegate.windowWidth/2, 50)];
        [elseLable setFrame:CGRectMake(20,delegate.windowHeight-100,delegate.windowWidth-40,20)];

    }else{
        [elseLable setFrame:CGRectMake(20,delegate.windowHeight-80,delegate.windowWidth-40,20)];
        [loginBtn setFrame:CGRectMake(0,delegate.windowHeight-50,delegate.windowWidth/2, 50)];
        [signupBtn setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-50,delegate.windowWidth/2, 50)];
    }
    if (is_iPhoneX) {
        [seperator setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-55,1,25)];
    }else{
        [seperator setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-37.5,1,25)];
    }
    [seperator setBackgroundColor:[UIColor colorWithRed:68.0/255.0f green:68.0/255.0f blue:68.0/255.0f alpha:0.3f]];
    CALayer *rightBorder = [CALayer layer];
    rightBorder.frame = CGRectMake(delegate.windowWidth/2, 0,1,50);
    [rightBorder setBackgroundColor:whitecolor.CGColor];
    [self settingLoginButtons];
}

-(void) settingLoginButtons
{
    UIImageView *fbImage = [[[UIImageView alloc]init]autorelease];
    UIImageView *twittImage = [[[UIImageView alloc]init]autorelease];
    UIImageView *googleImage = [[[UIImageView alloc]init]autorelease];
    
    UILabel * facebookLabel = [[[UILabel alloc]init]autorelease];
    [facebookLabel setFrame:CGRectMake(0,0,facebookBtn.frame.size.width,facebookBtn.frame.size.height)];
    [facebookLabel setTextColor:[UIColor whiteColor]];
    [facebookLabel setTextAlignment:NSTextAlignmentCenter];
    [facebookLabel setText:[delegate.languageDict objectForKey:@"Facebook"]];
    [facebookLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [facebookBtn addSubview:facebookLabel];
    
    UILabel * twitterLabel = [[[UILabel alloc]init]autorelease];
    [twitterLabel setFrame:CGRectMake(0,0,twitterBtn.frame.size.width,twitterBtn.frame.size.height)];
    [twitterLabel setTextColor:[UIColor whiteColor]];
    [twitterLabel setTextAlignment:NSTextAlignmentCenter];
    [twitterLabel setText:[delegate.languageDict objectForKey:@"Twitter"]];
    [twitterLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [twitterBtn addSubview:twitterLabel];
    
    UILabel * googleLabel = [[[UILabel alloc]init]autorelease];
    [googleLabel setFrame:CGRectMake(0,0,googlePlusBtn.frame.size.width,googlePlusBtn.frame.size.height)];
    [googleLabel setTextColor:[UIColor whiteColor]];
    [googleLabel setTextAlignment:NSTextAlignmentCenter];
    [googleLabel setText:[delegate.languageDict objectForKey:@"Google"]];
    [googleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [googlePlusBtn addSubview:googleLabel];
    
    [fbImage setFrame:CGRectMake(3,5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
    [twittImage setFrame:CGRectMake(3,5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
    [googleImage setFrame:CGRectMake(3,5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [fbImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height),5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
        [twittImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height), 5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
        [googleImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height),5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
    }
    [fbImage setImage:[UIImage imageNamed:@"fb_icon.png"]];
    [googleImage setImage:[UIImage imageNamed:@"g_icon.png"]];
    [twittImage setImage:[UIImage imageNamed:@"t_icon.png"]];
    [fbImage setContentMode:UIViewContentModeScaleAspectFit];
    [googleImage setContentMode:UIViewContentModeScaleAspectFit];
    [twittImage setContentMode:UIViewContentModeScaleAspectFit];
    [facebookBtn addSubview:fbImage];
    [twitterBtn addSubview:twittImage];
    [googlePlusBtn addSubview:googleImage];
    
    
    [facebookBtn.layer setCornerRadius:5];
    [twitterBtn.layer setCornerRadius:5];
    [googlePlusBtn.layer setCornerRadius:5];
    
    [facebookBtn.layer setMasksToBounds:YES];
    [twitterBtn.layer setMasksToBounds:YES];
    [googlePlusBtn.layer setMasksToBounds:YES];
    
    
}

#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
-(void)viewWillDisappear:(BOOL)animated
{
    if(!delegate.hideBarFromDetailpage){
        [self.tabBarController.tabBar setHidden:NO];
        [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        [self.navigationController setNavigationBarHidden:NO];
        [self.navigationController.navigationBar setBottomBorderColor:lineviewColor height:0];
    }
    else
    {
        delegate.hideBarFromDetailpage = NO;
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        [self.navigationController.navigationBar setBottomBorderColor:lineviewColor height:0];
        
    }
    
    [super viewWillDisappear:YES];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc
{
    [_Mainview release];
    [loginBtn release];
    [signupBtn release];
    [skipBtn release];
    [descriptionLabel release];
//    if (@available(iOS 13.0, *)) {
//        [[NSNotificationCenter defaultCenter] removeObserver:self name:ASAuthorizationAppleIDProviderCredentialRevokedNotification object:nil];
//    }
    [term1 release];
    [term2 release];
    [TAC release];
    [PP release];
    [super dealloc];
    
}

#pragma  mark - redirect to login page

- (IBAction)loginBtnTapped:(id)sender {
    //[self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    
    SignInFrontPage * pageObj = [[SignInFrontPage alloc]initWithNibName:@"SignInFrontPage" bundle:nil];
    
    // [self.view.window.rootViewController presentModalViewController:pageObj animated:NO];
    
    // [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
    [self presentViewController:pageObj animated:YES completion:nil];
    [pageObj release];
    
    
    
}

#pragma  mark - redirect to signup page

- (IBAction)signupBtnTapped:(id)sender {
    SignUpPage * signupPageObj = [[SignUpPage alloc]initWithNibName:@"SignUpPage" bundle:nil];
    // [self.navigationController pushViewController:signupPageObj animated:YES];
    [signupPageObj setModalPresentationStyle:UIModalPresentationFullScreen];
    [self presentViewController:signupPageObj animated:YES completion:nil];
    
    [signupPageObj release];
}

#pragma  mark - redirect to rootViewnavigation

- (IBAction)skipBtnTapped:(id)sender {
    delegate.tabID = 0;
    [self viewWillDisappear:YES];

    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;

//    if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
//    }
    [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    
    //    [self.navigationController popToRootViewControllerAnimated:YES];
    //        [delegate.tabViewControllerObj.tabBarController selectTab:0];
    //[self .navigationController popToRootViewControllerAnimated:YES];
}
#pragma mark - Facebook Action

-(IBAction)facebookButtonTapped:(id)sender
{
    [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    twitterFlag = NO;
    delegate.facebookflag=YES;
    FBSDKLoginButton *loginButton = [[FBSDKLoginButton alloc] init];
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
    NSArray *permissions = [[NSArray alloc] initWithObjects:
                            @"email",
                            nil];
    loginButton.permissions = permissions;
    [permissions release];
    [self facebookOpenSession];
}

- (void)facebookOpenSession
{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    NSArray *permissions = [[NSArray alloc] initWithObjects:@"public_profile", @"email",nil];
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
                FBSDKGraphRequest * graphRequest =[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
                                                                                    parameters:@{@"fields": @"picture, email,name,first_name,last_name"} ];
                FBSDKGraphRequestConnection *connection = [[FBSDKGraphRequestConnection alloc] init];

                
                [connection addRequest:graphRequest completion:^(id<FBSDKGraphRequestConnecting>  _Nullable connection, id  _Nullable result, NSError * _Nullable error) {
                        if(result)
                                {
                                    [self newFbLoginFunction:result];

                                    if ([result objectForKey:@"id"])
                                    {

                                        NSLog(@"User id : %@",[result objectForKey:@"id"]);

                                    }
                                }else{
                                    
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                                                 message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"FailedLogin"]]
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
                                    
                                }
                }];
                
                [connection start];
           /*     [connection addRequest:graphRequest completionHandler:^(FBSDKGraphRequestConnection *connection, id result, NSError *error) {

                    if (!error) {
                        if ([result objectForKey:@"email"]!=NULL)
                        {
                            [self newFbLoginFunction:result];
                        }
                        else{
                            
                            UIAlertController * alert = [UIAlertController
                                                         alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                                         message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"FailedLogin"]]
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
                    else{
                    }
                }];*/
                
//                [[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
//                                                   parameters:@{@"fields": @"picture, email,name,first_name,last_name"} ]
//                 startWithCompletionHandler:^(FBSDKGraphRequestConnection *connection, id result, NSError *error) {
//                     if (!error) {
//                         if ([result objectForKey:@"email"]!=NULL)
//                         {
//                             [self newFbLoginFunction:result];
//                         }
//                         else{
//
//                             UIAlertController * alert = [UIAlertController
//                                                          alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
//                                                          message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"FailedLogin"]]
//                                                          preferredStyle:UIAlertControllerStyleAlert];
//                             UIAlertAction* yesButton = [UIAlertAction
//                                                         actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                         style:UIAlertActionStyleDefault
//                                                         handler:^(UIAlertAction * action) {
//                                                         }];
//                             [alert addAction:yesButton];
//                             [self presentViewController:alert animated:YES completion:nil];
//
//                         }
//                     }
//                     else{
//                     }
//                 }];
            }
            else
            {
                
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
-(void) newFbLoginFunction:(id)user
{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [userDetailsArray addObject:[user objectForKey:@"id"]];
    [userDetailsArray addObject:[user objectForKey:@"name"]];
    [userDetailsArray addObject:[user objectForKey:@"last_name"]];
    [userDetailsArray addObject:[user objectForKey:@"email"]];
    NSUserDefaults *userinfodefaults=[NSUserDefaults standardUserDefaults];
    [[NSUserDefaults standardUserDefaults]synchronize];
    [userinfodefaults setObject:userDetailsArray forKey:@"userinfo"];
    [userinfodefaults synchronize];
    NSString * imageurl = [NSString stringWithFormat:@"http://graph.facebook.com/%@/picture?width=9999",[user objectForKey:@"id"]];
    imageurl =  [imageurl stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
//    imageurl = [imageurl stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    [self socialSignIn:@"facebook" sID:[user objectForKey:@"id"] sFname:[user objectForKey:@"first_name"] sLname:[user objectForKey:@"last_name"] sMail:[user objectForKey:@"email"] imageurl:imageurl];
}
#pragma mark - Google Action

-(IBAction)googleButtonTapped:(id)sender
{
    
    twitterFlag = NO;
    delegate.facebookflag=NO;
    [[GIDSignIn sharedInstance] signOut];
    [[GIDSignIn sharedInstance] signIn];
}
#pragma mark  GIDSignInDelegate

- (void)signIn:(GIDSignIn *)signIn didSignInForUser:(GIDGoogleUser *)user
     withError:(NSError *)error
{
    [self reportAuthStatus];
}

- (void)signIn:(GIDSignIn *)signIn didDisconnectWithUser:(GIDGoogleUser *)user
     withError:(NSError *)error
{
    [self reportAuthStatus];
}
- (void)signIn:(GIDSignIn *)signIn presentViewController:(UIViewController *)viewController
{
    [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    [viewController setModalPresentationStyle:UIModalPresentationFullScreen];
    [self.view.window.rootViewController presentViewController:viewController animated:YES completion:nil];
}
- (void)signIn:(GIDSignIn *)signIn dismissViewController:(UIViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)presentSignInViewController:(UIViewController *)viewController
{
    [[self navigationController] pushViewController:viewController animated:YES];
}

#pragma mark  Helper methods

// Updates the GIDSignIn shared instance and the GIDSignInButton
// to reflect the configuration settings that the user set
- (void)adoptUserSettings {
    // There should only be one selected color scheme
}

- (void)reportAuthStatus {
    [self refreshUserInfo];
}

// Update the interface elements containing user data to reflect the
// currently signed in user.
- (void)refreshUserInfo
{
    if ([GIDSignIn sharedInstance].currentUser.userID!=NULL)
    {
        NSURL *imageURL =
        [[GIDSignIn sharedInstance].currentUser.profile imageURLWithDimension:500];
        
        NSString * imageurl = [NSString stringWithFormat:@"%@",imageURL];
        imageurl = [imageurl stringByReplacingOccurrencesOfString:@"https://" withString:@"http://"];
        
        [self socialSignIn:@"google" sID:[GIDSignIn sharedInstance].currentUser.userID sFname:[GIDSignIn sharedInstance].currentUser.profile.name sLname:@"" sMail:[GIDSignIn sharedInstance].currentUser.profile.email imageurl:imageurl];
    }
    else
    {
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }
}

#pragma mark - twitter Action

-(BOOL)isEmpty:(NSString *)str{
    if([str isKindOfClass:[NSNull class]] || [str isEqualToString:@""]||[str isEqualToString:@"NULL"]||[str isEqualToString:@"(null)"]||str==nil || [str isEqualToString:@"<null>"]||[str isEqualToString:@"Json Error"]||[str isEqualToString:@"0"]){
        return YES;
    }
    return NO;
}

-(void)GetTwitterUserDetailsAssociateWithTwitterID:(NSString *)userID
{
    
}
- (BOOL)validateEmailWithString:(NSString*)email
{
    NSString *emailRegex = @"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    return [emailTest evaluateWithObject:email];
}

-(void) twitterTesting:(NSString*) sID
{
    [self socialSignIn:@"twitter" sID:sID sFname:[twitter objectAtIndex:2] sLname:[twitter objectAtIndex:2] sMail:@"" imageurl:[twitter objectAtIndex:3]];
}

-(void) showAlert
{
    
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                 message:[delegate.languageDict objectForKey:@"phonesettingserror"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];

}
-(void) alertControlForTwitter
{
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:[delegate.languageDict objectForKey:@"twitterlogin"]
                                          message:@""
                                          preferredStyle:UIAlertControllerStyleAlert];
    
    [alertController addTextFieldWithConfigurationHandler:^(UITextField *textField)
     {
         textField.placeholder = NSLocalizedString([delegate.languageDict objectForKey:@"emailaddress"], [delegate.languageDict objectForKey:@"email"]);
     }];
    
    UIAlertAction *okAction = [UIAlertAction
                               actionWithTitle:NSLocalizedString(@"OK", @"OK action")
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action)
                               {
                                   UITextField *login = alertController.textFields.firstObject;
                                   [login resignFirstResponder];
                                   if ([delegate validateEmail:login.text])
                                   {
                                       [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
                                       [self socialSignIn:@"twitter" sID:[twitter objectAtIndex:1] sFname:[twitter objectAtIndex:0] sLname:[twitter objectAtIndex:2] sMail:login.text imageurl:[twitter objectAtIndex:3]];
                                   }
                               }];
    [alertController addAction: okAction];
    [self.view.window.rootViewController presentViewController: alertController animated: YES completion: nil];
}



-(void)socialSignIn:(NSString*)type sID:(NSString*)idval sFname:(NSString*)sFname sLname:(NSString*)sLname sMail:(NSString*)sMail imageurl:(NSString*)imageurl
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@sociallogin",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
        
        
        
        NSString *userUpdate ;
        if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_ url=%@&country_name=%@&state_name=%@&city_name=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"]];
        }else{
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl];
        }
        NSLog(@"SOCIAL LOGIN PARAMS %@",userUpdate);
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil)
                {
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating_user_count"] forKey:@"rating_user_count"];

                        [[NSUserDefaults standardUserDefaults] synchronize];
                        dispatch_async(dispatch_get_main_queue(), ^{
                        [delegate adminchecking];
                        
                        [self addingDeviceForDeviceToken];
                        [delegate getProfileInfo];
                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;

                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                        if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                        {
                            [self alertControlForTwitter];
                        }
                        else
                        {
                            delegate.tabID = 0;
                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                            [self stopLoading];
                            [delegate.navi setNavigationBarHidden:YES];
                            delegate.window.rootViewController = delegate.navi;
                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;

                        }
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                            [self stopLoading];
                        });
                    }
                }
                else
                {
                    [self stopLoading];
                }
            }];
            [dataTask resume];
    }
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-50)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoadig
{
    [delegate.window setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    
}
-(void) stopLoading
{
    [delegate.window setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    
}



-(void) addingDeviceForDeviceToken
{
    if ([delegate.devicetokenArray count]!=0)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else
        {
            UIDevice *device = [UIDevice currentDevice];
            NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
            
                NSString *refreshedToken = [[FIRInstanceID instanceID] token];
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@adddeviceid",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=%@&userid=%@&devicetype=0&deviceToken=%@&devicemode=%@&lang_type=%@",restAuth,currentDeviceId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],refreshedToken,devicemodeValue,[delegate gettingLanguageCode]];
                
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
    }
}

#pragma  mark - alert




-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    NSString * subject = [delegate.languageDict objectForKey:@"alertHeader"];
    if (tag==0)
    {
        subject = [delegate.languageDict objectForKey:@"successHeader"];
    }
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                            
                                                        }];
    [controller addAction: alertAction];
    
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

// APPLE DEVELOPER LOGIN


- (void)observeAppleSignInState {
    if (@available(iOS 13.0, *)) {
        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
        [center addObserver:self selector:@selector(handleSignInWithAppleStateChanged:) name:ASAuthorizationAppleIDProviderCredentialRevokedNotification object:nil];
    }
}

- (void)handleSignInWithAppleStateChanged:(id)noti {
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"%@", noti);
}

- (void)perfomExistingAccountSetupFlows {
    if (@available(iOS 13.0, *)) {
        // A mechanism for generating requests to authenticate users based on their Apple ID.
        ASAuthorizationAppleIDProvider *appleIDProvider = [ASAuthorizationAppleIDProvider new];
        // An OpenID authorization request that relies on the user’s Apple ID.
        ASAuthorizationAppleIDRequest *authAppleIDRequest = [appleIDProvider createRequest];
        authAppleIDRequest.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        // A mechanism for generating requests to perform keychain credential sharing.
        ASAuthorizationPasswordRequest *passwordRequest = [[ASAuthorizationPasswordProvider new] createRequest];
        
        NSMutableArray <ASAuthorizationRequest *>* mArr = [NSMutableArray arrayWithCapacity:2];
        if (authAppleIDRequest) {
            [mArr addObject:authAppleIDRequest];
        }
        if (passwordRequest) {
            [mArr addObject:passwordRequest];
        }
        // ASAuthorizationRequest：A base class for different kinds of authorization requests.
        NSArray <ASAuthorizationRequest *>* requests = [mArr copy];
        
        // A controller that manages authorization requests created by a provider.
        // Creates a controller from a collection of authorization requests.
        ASAuthorizationController *authorizationController = [[ASAuthorizationController alloc] initWithAuthorizationRequests:requests];

        // A delegate that the authorization controller informs about the success or failure of an authorization attempt.
        authorizationController.delegate = self;
        // A delegate that provides a display context in which the system can present an authorization interface to the user.
        authorizationController.presentationContextProvider = self;
        
        // starts the authorization flows named during controller initialization.
        [authorizationController performRequests];
    }
}


#pragma mark - Actions

- (void)handleAuthrization:(UIButton *)sender {
    if (@available(iOS 13.0, *)) {
        // A mechanism for generating requests to authenticate users based on their Apple ID.
        ASAuthorizationAppleIDProvider *appleIDProvider = [ASAuthorizationAppleIDProvider new];
        
        // Creates a new Apple ID authorization request.
        ASAuthorizationAppleIDRequest *request = appleIDProvider.createRequest;
        // The contact information to be requested from the user during authentication.
        request.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        
        // A controller that manages authorization requests created by a provider.
        ASAuthorizationController *controller = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
        
        // A delegate that the authorization controller informs about the success or failure of an authorization attempt.
        controller.delegate = self;
        
        // A delegate that provides a display context in which the system can present an authorization interface to the user.
        controller.presentationContextProvider = self;
        
        // starts the authorization flows named during controller initialization.
        [controller performRequests];
    }
}
 
#pragma mark - Delegate

 - (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithAuthorization:(ASAuthorization *)authorization  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"%@", controller);
    NSLog(@"%@", authorization);
    
    NSLog(@"authorization.credential：%@", authorization.credential);
        
    if ([authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]) {
        // ASAuthorizationAppleIDCredential
        ASAuthorizationAppleIDCredential *appleIDCredential = authorization.credential;
        NSString *user = appleIDCredential.user;
        [[NSUserDefaults standardUserDefaults] setValue:user forKey:setCurrentIdentifier];
        
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
            [userDetailsArray addObject:appleIDCredential.user];
        if (appleIDCredential.email != nil) {
            [userDetailsArray addObject:appleIDCredential.fullName.givenName];
            [userDetailsArray addObject:appleIDCredential.fullName.familyName];
            [userDetailsArray addObject:appleIDCredential.email];
        }
            NSUserDefaults *userinfodefaults=[NSUserDefaults standardUserDefaults];
            [[NSUserDefaults standardUserDefaults]synchronize];
            [userinfodefaults setObject:userDetailsArray forKey:@"userinfo"];
            [userinfodefaults synchronize];
        ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"false"]);
        
        
            [self socialSignIn:@"apple" sID:appleIDCredential.user sFname:appleIDCredential.fullName.givenName sLname:appleIDCredential.fullName.familyName sMail:appleIDCredential.email imageurl:@""];

        
    } else if ([authorization.credential isKindOfClass:[ASPasswordCredential class]]) {
//        ASPasswordCredential *passwordCredential = authorization.credential;
//        NSString *user = passwordCredential.user;
//        NSString *password = passwordCredential.password;
//        [mStr appendString:user?:@""];
//        [mStr appendString:password?:@""];
//        [mStr appendString:@"\n"];
//        NSLog(@"mStr：%@", mStr);
    } else {
//         mStr = [@"check" mutableCopy];
    }
}
 

- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"error ：%@", error);
    NSString *errorMsg = nil;
    switch (error.code) {
        case ASAuthorizationErrorCanceled:
            errorMsg = @"ASAuthorizationErrorCanceled";
            break;
        case ASAuthorizationErrorFailed:
            errorMsg = @"ASAuthorizationErrorFailed";
            break;
        case ASAuthorizationErrorInvalidResponse:
            errorMsg = @"ASAuthorizationErrorInvalidResponse";
            break;
        case ASAuthorizationErrorNotHandled:
            errorMsg = @"ASAuthorizationErrorNotHandled";
            break;
        case ASAuthorizationErrorUnknown:
            errorMsg = @"ASAuthorizationErrorUnknown";
            break;
    }
    
//    NSMutableString *mStr = [appleIDLoginInfoTextView.text mutableCopy];
//    [mStr appendString:errorMsg];
//    [mStr appendString:@"\n"];
//    appleIDLoginInfoTextView.text = [mStr copy];
    
    if (errorMsg) {
        return;
    }
    
    if (error.localizedDescription) {
//        NSMutableString *mStr = [appleIDLoginInfoTextView.text mutableCopy];
//        [mStr appendString:error.localizedDescription];
//        [mStr appendString:@"\n"];
//        appleIDLoginInfoTextView.text = [mStr copy];
    }
    NSLog(@"controller requests：%@", controller.authorizationRequests);
    /*
     ((ASAuthorizationAppleIDRequest *)(controller.authorizationRequests[0])).requestedScopes
     <__NSArrayI 0x2821e2520>(
     full_name,
     email
     )
     */
}
 
//! Tells the delegate from which window it should present content to the user.
 - (ASPresentationAnchor)presentationAnchorForAuthorizationController:(ASAuthorizationController *)controller  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"window：%s", __FUNCTION__);
    return self.view.window;
}


- (IBAction)PP:(id)sender {
    NSString*myurl=@"https://stufful.com/message/help?details=privacy-policy";
       if( [[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:myurl]])
       [[UIApplication sharedApplication] openURL:[NSURL URLWithString:myurl]];
}

- (IBAction)TAC:(id)sender {
    NSString*myurl=@"https://stufful.com/message/help?details=terms-and-policy";

      if( [[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:myurl]])
          [[UIApplication sharedApplication] openURL:[NSURL URLWithString:myurl]];
}
@end

