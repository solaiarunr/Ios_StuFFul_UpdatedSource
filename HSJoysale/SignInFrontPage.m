//
//  SignInFrontPage.m
//  HSJoysale
//
//  Created by BTMANI on 05/12/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "SignInFrontPage.h"
#import "AppDelegate.h"
#import <GoogleSignIn/GoogleSignIn.h>
#import <Twitter/Twitter.h>
#import <Social/Social.h>
#import "SignUpPage.h"
#import "TabViewController.h"
#import "welcomeScreen.h"

@interface SignInFrontPage ()

@end

@implementation SignInFrontPage
@synthesize accountStore;

- (void)viewDidLoad
{
    [super viewDidLoad];

    //Class initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    userDetailsArray = [[NSMutableArray alloc]initWithCapacity:0];
    twitter = [[NSMutableArray alloc]initWithCapacity:0];
    defaultTwitDict = [[NSMutableDictionary alloc]initWithCapacity:0];

    forgotPopupEnable = false;

    //Properties
    [_MainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    forgetPopUp = [[UIView alloc]init];
//    [forgetPopUp setHidden:YES];
//    [skipBtn setTitle:[delegate.languageDict objectForKey:@"skip"] forState:UIControlStateNormal];
    [signinBtn setTitle:[delegate.languageDict objectForKey:@"login"] forState:UIControlStateNormal];
    [signupBtn setTitle:[delegate.languageDict objectForKey:@"signup_not_member"] forState:UIControlStateNormal];
    [ForgetPassword setTitle:[delegate.languageDict objectForKey:@"forgetpassword"] forState:UIControlStateNormal];
    [ForgetPassword.titleLabel setAdjustsFontSizeToFitWidth:YES];
//    [userNameTextField setPlaceholder:[delegate.languageDict objectForKey:@"email"]];
//    [passwordTextField setPlaceholder:[delegate.languageDict objectForKey:@"password"]];
    
    [userPlaceHolderLabel setText:[delegate.languageDict objectForKey:@"email"]];
    [passwordPlaceHolderLabel setText:[delegate.languageDict objectForKey:@"password"]];

    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [userNameTextField setTextAlignment:NSTextAlignmentRight];
        userNameTextField.adjustsFontSizeToFitWidth = YES;
        [passwordTextField setTextAlignment:NSTextAlignmentRight];
        [userPlaceHolderLabel setTextAlignment:NSTextAlignmentRight];
        [passwordPlaceHolderLabel setTextAlignment:NSTextAlignmentRight];

    }
    [signinBtn setBackgroundColor:AppThemeColor];

    //Apperance
    [term1 setText:@"By continuing, you agree to our"];
       [term2 setText:@"and"];
       [TAC setTitle:@"Terms and Condition" forState:UIControlStateNormal];
       [PP setTitle:@"Privacy Policy" forState:UIControlStateNormal];
       if(is_iPhoneX)
       {
       [term1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight-250,250,20)];
       [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight-230,150,20)];
       [term2 setFrame:CGRectMake(TAC.bounds.size.width+50,delegate.windowHeight-230,150,20)];
       [PP setFrame:CGRectMake(term2.bounds.size.width+60,delegate.windowHeight-230,150,20)];
       }else{
           [term1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight-140,250,20)];
           [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight-120,150,20)];
           [term2 setFrame:CGRectMake(TAC.bounds.size.width+50,delegate.windowHeight-120,150,20)];
           [PP setFrame:CGRectMake(term2.bounds.size.width+60,delegate.windowHeight-120,150,20)];
       }
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    
    [self.view setBackgroundColor:whitecolor];
    [self.view addSubview:forgetPopUp];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    
    [self.navigationController setNavigationBarHidden:YES];
    [skipBtn.titleLabel setFont:ButtonFont];
    [skipBtn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    skipBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);

    //Function call
    [self loadingIndicator];
    [self setFrame];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - Set View to main frame

-(void) setFrame
{
    float percentage = (delegate.windowHeight*1)/100;

    [skipBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    
    [logoTextLabel setFrame:CGRectMake(30,percentage*15,delegate.windowWidth-60,40)];
    [descriptionLabel setFrame:CGRectMake(20,logoTextLabel.frame.size.height+logoTextLabel.frame.origin.y,delegate.windowWidth-40,percentage*13)];
    
    [userPlaceHolderLabel setFrame:CGRectMake(30,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+30,delegate.windowWidth-60,20)];
    [userNameTextField setFrame:CGRectMake(30,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+50,delegate.windowWidth-60,40)];
    [passwordPlaceHolderLabel setFrame:CGRectMake(30,userNameTextField.frame.size.height+userNameTextField.frame.origin.y+10,delegate.windowWidth-60,20)];
    [passwordTextField setFrame:CGRectMake(30,userNameTextField.frame.size.height+userNameTextField.frame.origin.y+30,delegate.windowWidth-60,40)];
    
    [signinBtn setFrame:CGRectMake(30,passwordTextField.frame.size.height+passwordTextField.frame.origin.y+20,delegate.windowWidth-60,40)];
    [signupBtn setFrame:CGRectMake(30,signinBtn.frame.size.height+signinBtn.frame.origin.y+10,delegate.windowWidth-60,40)];
    
    [signinBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [signupBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];

//    [signinBtn.titleLabel setFont:ButtonFont];
//    [signupBtn.titleLabel setFont:ButtonFont];

    [signinBtn.layer setCornerRadius:5];
    [signupBtn.layer setCornerRadius:5];
    
    [signinBtn.layer setMasksToBounds:YES];
    [signupBtn.layer setMasksToBounds:YES];

    if (is_iPhoneX) {
        [ForgetPassword setFrame:CGRectMake(delegate.windowWidth-150,50,140,30)];
        [skipBtn setFrame:CGRectMake(0,45,50,40)];
    }else{
        [ForgetPassword setFrame:CGRectMake(delegate.windowWidth-150,30,140,30)];
        [skipBtn setFrame:CGRectMake(0,30,50,40)];
    }

    
    [self setColorForView];
    
//    [descriptionLabel setText:[delegate.languageDict objectForKey:@"startmaking"]];
    [logoTextLabel setText:[delegate.languageDict objectForKey:@"login"]];
    
    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:[delegate.languageDict objectForKey:@"startmaking"]];
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.alignment = NSTextAlignmentCenter;
    [paragraphStyle setLineSpacing:3.0];
    [descriptionLabel setNumberOfLines:0];
    
    [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [[delegate.languageDict objectForKey:@"startmaking"] length])];
    
    [descriptionLabel setAttributedText:attributedText];


    
    [signupView setFrame:CGRectMake(5, (delegate.windowHeight/2)-(signupView.frame.size.height/2), delegate.windowWidth-10, signupView.frame.size.height)];
    
    ForgetPassword.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [ForgetPassword addTarget:self action:@selector(popupDesign) forControlEvents:UIControlEventTouchUpInside];
    signupBtn.contentHorizontalAlignment=UIControlContentHorizontalAlignmentCenter;
    
    [newUserLabel setText:@"New User?"];
    [newUserLabel setFont:[UIFont fontWithName:appFontBold size:12]];
    [newUserLabel setTextAlignment:NSTextAlignmentRight];
    [newUserLabel setTextColor:AppTextColor];
    
   // [self popupDesign];
    
    
}

-(void) setColorForView
{
    
    [descriptionLabel setFont:[UIFont fontWithName:appFontRegular size:16.0]];
    [logoTextLabel setFont:[UIFont fontWithName:appFontBold size:30.0]];
    [ForgetPassword.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15.0]];

    
    [logoTextLabel setTextColor:headercolor];
    [descriptionLabel setTextColor:headercolor];
    [ForgetPassword setTitleColor:headercolor forState:UIControlStateNormal];
    [ForgetPassword setTitleColor:headercolor forState:UIControlStateSelected];
    //[skipBtn setTitleColor:SignSignupTextColor forState:UIControlStateNormal];
    //[skipBtn setTitleColor:SignSignupTextColor forState:UIControlStateSelected];

    
    signupBtn.layer.borderWidth = 1;
    signupBtn.layer.borderColor = AppThemeColor.CGColor;
    [signupBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [signupBtn setTitleColor:AppThemeColor forState:UIControlStateSelected];


    
    [userNameTextField setBackgroundColor:[UIColor clearColor]];
    userNameTextField.selectedLineColor = lineviewColor;
    userNameTextField.placeHolderColor = SignSignupTextColor;
    userNameTextField.selectedPlaceHolderColor = SignSignupTextColor;
    userNameTextField.textColor = headercolor;
    userNameTextField.lineColor = lineviewColor;
    [userNameTextField setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    [passwordTextField setBackgroundColor:[UIColor clearColor]];
    passwordTextField.selectedLineColor = lineviewColor;
    passwordTextField.placeHolderColor = SignSignupTextColor;
    passwordTextField.selectedPlaceHolderColor = SignSignupTextColor;
    passwordTextField.textColor = headercolor;
    passwordTextField.lineColor = lineviewColor;
    [passwordTextField setFont:[UIFont fontWithName:appFontRegular size:18]];
    [passwordTextField setSecureTextEntry:YES];
    
    
    [userPlaceHolderLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [passwordPlaceHolderLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [userPlaceHolderLabel setTextColor:graycolor];
    [passwordPlaceHolderLabel setTextColor:graycolor];
    


    
    [[UITextField appearance] setTintColor:SignSignupTextColor];

}


#pragma mark - go to mainViewController

- (IBAction)skipBtnTapped:(id)sender {
    delegate.tabID = 0;
    welcomeScreen * signupPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:signupPageObj animated:YES completion:nil];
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
#pragma mark - Signup Action

-(IBAction)signupButtonTapped:(id)sender
{

    SignUpPage * signupPageObj = [[SignUpPage alloc]initWithNibName:@"SignUpPage" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:signupPageObj animated:YES completion:nil];
   // [self.navigationController pushViewController:signupPageObj animated:YES];
    [signupPageObj release];
}

#pragma mark - Joysale Login Action

-(IBAction)loginButtonTapped:(id)sender
{
    [self.view endEditing:YES];
    twitterFlag = NO;
    if (userNameTextField.text.length!=0 && passwordTextField.text.length!=0)
    {
        if ([delegate validateEmail:userNameTextField.text])
        {
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
            if ([delegate connectedToNetwork] == NO)
            {
                [delegate networkError];
            }else
            {
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@login",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                NSCharacterSet *set = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ0123456789"];

                NSString *encodedPassword = [passwordTextField.text stringByAddingPercentEncodingWithAllowedCharacters:set];

                    NSString *userUpdate =[NSString stringWithFormat:@"%@&password=%@&email=%@",restAuth,encodedPassword,userNameTextField.text];
                    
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
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                            [tempDict addEntriesFromDictionary:responseDictionary];
                            dispatch_async(dispatch_get_main_queue(), ^{
                                
                                    if (passwordTextField.text.length!=0)
                                    {
                                        [[NSUserDefaults standardUserDefaults]setObject:passwordTextField.text forKey:@"PASSWORD"];
                                        [[NSUserDefaults standardUserDefaults]synchronize];
                                    }
                                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                    [defaultDict addEntriesFromDictionary:tempDict];
                                    
                                    NSLog(@"%@",defaultDict);
                                    
                                    if ([[[defaultDict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                                    {
                                        dispatch_async(dispatch_get_main_queue(), ^{

                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"user_id"] forKey:@"USERID"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"user_name"] forKey:@"user_name"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"photo"] forKey:@"photo"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"full_name"] forKey:@"full_name"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[defaultDict objectForKey:@"rating"] forKey:@"rating"];
                                            [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating_user_count"] forKey:@"rating_user_count"];

                                        [[NSUserDefaults standardUserDefaults] synchronize];
                                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;                                        
                                        [self addingDeviceForDeviceToken];
                                        [delegate getProfileInfo];
                                        
                                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                        if([[defaultDict objectForKey:@"user_id"]isEqualToString:[defaultDict objectForKey:@"user_name"]])
                                        {
                                            //                [self alertControlForTwitter];
                                        }
                                        else
                                        {
                                            delegate.tabID = 0;
                                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                                            [delegate.navi setNavigationBarHidden:YES];
                                        delegate.window.rootViewController = delegate.navi;
                                        }
                                        });
                                    }
                                
                            });
                        }
                        else
                        {
                            dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                            [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                            });
    
                        }
                    }];
                    [dataTask resume];
            }
        }
        else
        {
            [self showAlertconroll:[delegate.languageDict objectForKey:@"Please enter valid Email address"] tag:1];
        }
    }
    else
    {
        [self showAlertconroll:[delegate.languageDict objectForKey:@"Please fill all the details and continue"] tag:1];
    }
}

#pragma mark - Forget password Action

-(void)popupDesign
{
    
    //    [forgetPopUp setHidden:NO];
    //    [forgetPopUp setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.4]];
    
    if (!forgotPopupEnable){
        forgotPopupEnable = true;
    self.popup = [KOPopupView popupView];
    [self.popup.handleView addSubview:forgetPopUp];
    forgetPopUp.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                     self.popup.handleView.frame.size.height/2.0);
    
    
    [forgetPopUp setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    [[forgetPopUp subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    //    [UIView beginAnimations:nil context:NULL];
    //    [UIView setAnimationBeginsFromCurrentState:YES];
    //    [UIView setAnimationDuration:0.5];
    //    [UIView commitAnimations];
    
    UIView *forgetpopupView = [[[UIView alloc]init]autorelease];
    UILabel *titleLbl = [[[UILabel alloc]init]autorelease];
    UIButton *resetbtn = [[[UIButton alloc]init]autorelease];
    UIButton *cancelbtn = [[[UIButton alloc]init]autorelease];
    UIButton *popHideBtn = [[[UIButton alloc]init]autorelease];
    UIView *lineView = [[[UIView alloc]init] autorelease];

    recoverEmail = [[UITextField alloc]init];
    [recoverEmail becomeFirstResponder];
    
    [popHideBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [popHideBtn setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]];
    
    [forgetpopupView setFrame:CGRectMake(30, ((forgetPopUp.frame.size.height-180)/2)-35, delegate.windowWidth-60, 180)];
    [titleLbl setFrame:CGRectMake(0, 20, forgetpopupView.frame.size.width, 30)];
    [recoverEmail setFrame:CGRectMake(20, titleLbl.frame.origin.y+titleLbl.frame.size.height+30, forgetpopupView.frame.size.width-40, 30)];
    [lineView setFrame:CGRectMake(23, recoverEmail.frame.size.height+recoverEmail.frame.origin.y, forgetpopupView.frame.size.width-40, 1)];

    [lineView setBackgroundColor:lineviewColor];
    [forgetpopupView.layer setCornerRadius:5.0];
    UIView *empaddingView = [[[UIView alloc] initWithFrame:CGRectMake(0, 0,5,10)]autorelease];
    
    [resetbtn setFrame:CGRectMake(forgetpopupView.frame.size.width-160, 135, 80, 35)];
    [resetbtn setTitle:[delegate.languageDict objectForKey:@"reset"] forState:UIControlStateNormal];
    [resetbtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
    [resetbtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [resetbtn addTarget:self action:@selector(resetButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [resetbtn setBackgroundColor:[UIColor clearColor]];
    [resetbtn.titleLabel setAdjustsFontSizeToFitWidth:YES];

    [cancelbtn setFrame:CGRectMake(resetbtn.frame.size.width+resetbtn.frame.origin.x, 135, 80, 35)];
    [cancelbtn setTitle:[delegate.languageDict valueForKey:@"cancel"] forState:UIControlStateNormal];
    [cancelbtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
    [cancelbtn setTitleColor:AdvanceSearchPageColor forState:UIControlStateNormal];
    [cancelbtn addTarget:self action:@selector(hidePopUPView) forControlEvents:UIControlEventTouchUpInside];
    [cancelbtn setBackgroundColor:[UIColor clearColor]];
    [cancelbtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    
        [recoverEmail setPlaceholder:[delegate.languageDict valueForKey:@"Enter your email address"]];
    [recoverEmail setDelegate:self];
    [recoverEmail setFont:[UIFont fontWithName:appFontRegular size:14]];
    //[recoverEmail setBorderStyle:UITextBorderStyleNone];
    //[recoverEmail.layer setBorderWidth:1];
    //[recoverEmail.layer setBorderColor:AdvanceSearchPageColor.CGColor];
    recoverEmail.leftView = empaddingView;
    [recoverEmail setContentVerticalAlignment:UIControlContentVerticalAlignmentCenter];
    recoverEmail.leftViewMode = UITextFieldViewModeAlways;
    recoverEmail.delegate = self;
    [recoverEmail resignFirstResponder];
    
    

    
    [titleLbl setText:[delegate.languageDict objectForKey:@"forgetpassword"]];
    [titleLbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLbl setTextColor:[UIColor blackColor]];
    [titleLbl setTextAlignment:NSTextAlignmentCenter];
    [resetbtn.layer setCornerRadius:5.0];
    
    [popHideBtn addTarget:self action:@selector(hidePopUPView) forControlEvents:UIControlEventTouchUpInside];
    [forgetpopupView setBackgroundColor:[UIColor whiteColor]];
    [forgetpopupView addSubview:titleLbl];
    [forgetpopupView addSubview:recoverEmail];
    [forgetpopupView addSubview:resetbtn];
    [forgetpopupView addSubview:cancelbtn];
    [forgetpopupView addSubview:lineView];
    [forgetPopUp addSubview:popHideBtn];
    [forgetPopUp addSubview:forgetpopupView];
    //    [self.view bringSubviewToFront:forgetPopUp];
     [self ShowMorePopup];
        
    }
}

-(void)showForgetPopup
{
    [self ShowMorePopup];
}

-(void)hidePopUPView
{
    [self closePopup];
//    [forgetPopUp setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
//    [forgetPopUp setBackgroundColor:[UIColor clearColor]];
//    [recoverEmail resignFirstResponder];
//
//    [UIView beginAnimations:nil context:NULL];
//    [UIView setAnimationBeginsFromCurrentState:YES];
//    [UIView setAnimationDuration:0.5];
//    [forgetPopUp setFrame:CGRectMake(0,-delegate.windowHeight,delegate.windowWidth,delegate.windowHeight)];
//    [UIView commitAnimations];
}
-(void)resetButtonTapped
{
    if (recoverEmail.text.length!=0)
    {
        if ([delegate validateEmail:recoverEmail.text])
        {
            if ([delegate connectedToNetwork] == NO)
            {
                [delegate networkError];
            }
            else
            {
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@forgetpassword",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                    NSString *userUpdate =[NSString stringWithFormat:@"%@&email=%@",restAuth,recoverEmail.text];
                    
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
                                if( [[responseDictionary objectForKey:@"message"] isEqualToString:@"Reset password link has been mailed to you" ])
                                {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"resetPassword_true"]tag:0];
                                    });
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Reset password link has been mailed to you"])
                                {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"resetPassword_verified"]tag:0];
                                    });
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"User not found"]){
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"User not registered yet"]tag:1];
                                    });
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"User not verified yet, activate the account from the email"]){
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"resetPassword_verified"]tag:1];
                                    });
                                }
                                else
                                {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                                    });
                                }
                            }
                            else
                            {
                                if ([[responseDictionary objectForKey:@"message"] isEqualToString:@"User not found" ])
                                {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"User not registered yet"]tag:1];
                                    });
                                }
                                else
                                {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"admin_disabled"]tag:1];
                                    });
                                }
                            }
                            dispatch_async(dispatch_get_main_queue(), ^{
                            [forgetPopUp setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
                            [forgetPopUp setBackgroundColor:[UIColor clearColor]];
                            [UIView beginAnimations:nil context:NULL];
                            [UIView setAnimationBeginsFromCurrentState:YES];
                            [UIView setAnimationDuration:0.5];
                            [forgetPopUp setFrame:CGRectMake(0,-delegate.windowHeight,delegate.windowWidth,delegate.windowHeight)];
                            [UIView commitAnimations];
                            });
                        }
                    }];
                    [dataTask resume];
            [recoverEmail setText:@""];
            }
        }
        else
        {
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                         message:[delegate.languageDict objectForKey:@"enteremail"]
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
    else
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                     message:[delegate.languageDict objectForKey:@"entersometext"]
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

#pragma mark AddingDevice
-(void) addingDeviceForDeviceToken
{
    if ([delegate.devicetokenArray count]!=0)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else
        {
                NSString *refreshedToken = [[FIRInstanceID instanceID] token];
            UIDevice *device = [UIDevice currentDevice];
            NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
            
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
                            
                        }
                    }
                }];
                [dataTask resume];
            }
    }
}



#pragma mark  UITextfield Delegates
-(void)textFieldDidBeginEditing:(UITextField *)textField {
    
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range withString:string];
    if(textField == passwordTextField)
    {
        if([delegate.Passwordfilter containsString:string] || string.length==0)
        {
            return resultText.length <= 30;
        }
        else
        {
            return false;
        }
    }
    return YES;

}

-(void)textFieldDidEndEditing:(UITextField *)textField {
    if (textField.text.length==0)
    {
//        [textField setFont:[UIFont fontWithName:AppFontBold size:30]];
        
    }
    else
    {
//        [textField setFont:[UIFont fontWithName:AppFont size:20]];
    }
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    
    [textField resignFirstResponder];
    return YES;
}



#pragma  mark - alert




-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    NSString * subject = [delegate.languageDict objectForKey:@"alertHeader"];
    if (tag==0)
    {
        subject = [delegate.languageDict objectForKey:@"successHeader"];
    }else{
    }
//    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
//                                                                        message: message
//                                                                 preferredStyle: UIAlertControllerStyleAlert];
//    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
//                                                          style: UIAlertActionStyleDestructive
//                                                        handler: ^(UIAlertAction *action) {
//
//                                                        }];
//
//    [controller addAction: alertAction];

    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:message
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                }];
    
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];

    [self hidePopUPView];

  //  [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [signupView release];
    [ForgetPassword release];
    [_MainView release];
    [descriptionLabel release];
    [term1 release];
    [term2 release];
    [TAC release];
    [PP release];
    [super dealloc];
}

-(void)closePopup
{
    [self.popup hideAnimated:TRUE];
    forgotPopupEnable = false;

}

-(void) ShowMorePopup{
    [self.popup show];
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
