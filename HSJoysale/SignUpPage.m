//
//  SignUpPage.m
//  HSJoysale
//
//  Created by BTMANI on 18/12/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "SignUpPage.h"
#import "AppDelegate.h"
#import "welcomeScreen.h"
#import "TabViewController.h"
#import "SignInFrontPage.h"

@interface SignUpPage ()

@end

@implementation SignUpPage

- (void)viewDidLoad {
    [super viewDidLoad];

    // Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    // Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
    
    firstTime = NO;
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardFrameDidChange:)
                                                 name:UIKeyboardWillChangeFrameNotification object:nil];

    [self.view setBackgroundColor:whitecolor];
    [self.mainView setBackgroundColor:whitecolor];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
//    self.navigationController.interactivePopGestureRecognizer.delegate = self;
    [skipBtn.titleLabel setFont:ButtonFont];
    skipBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
   
    //Functionality
    numberOfSpaces = 0;
    [termlbl1 setText:@"By continuing, you agree to our"];
    [termlbl2 setText:@"and"];
    [TAC setTitle:@"Terms and Condition" forState:UIControlStateNormal];
    [PP setTitle:@"Privacy policy" forState:UIControlStateNormal];
    if(is_iPhoneX)
    {
    [termlbl1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight-100,250,20)];
    [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight-80,150,20)];
    [termlbl2 setFrame:CGRectMake(TAC.frame.size.width+50,delegate.windowHeight-80,150,20)];
    [PP setFrame:CGRectMake(termlbl2.frame.size.width+60,delegate.windowHeight-80,150,20)];
    }else{
        [termlbl1 setFrame:CGRectMake(delegate.windowWidth-300,delegate.windowHeight+20,250,20)];
        [TAC setFrame:CGRectMake(delegate.windowWidth-330,delegate.windowHeight+50,150,20)];
        [termlbl2 setFrame:CGRectMake(TAC.frame.size.width+50,delegate.windowHeight+50,150,20)];
        [PP setFrame:CGRectMake(termlbl2.frame.size.width+60,delegate.windowHeight+50,150,20)];
    }
    //Fuction call
    [self setFrame];
    [self loadingIndicator];
}
-(void)keyboardFrameDidChange:(NSNotification*)notification
{
   
    NSDictionary* info = [notification userInfo];
    kKeyBoardFrame = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    // [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-kKeyBoardFrame.size.height)];
    [UIView commitAnimations];
    

    
}

#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - Set Frame to main view

-(void) setFrame
{
    float percentage = (delegate.windowHeight*1)/100;
    
    [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];

    
    [logoTextLabel setFrame:CGRectMake(30,(percentage*15)-40,delegate.windowWidth-60,40)];
    [descriptionLabel setFrame:CGRectMake(20,logoTextLabel.frame.size.height+logoTextLabel.frame.origin.y,delegate.windowWidth-40,percentage*13)];
    
    [emailTextField setFrame:CGRectMake(20,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+40,delegate.windowWidth-40,40)];
    [usernameTextField setFrame:CGRectMake(20,emailTextField.frame.size.height+emailTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [fullnameTextField setFrame:CGRectMake(20,usernameTextField.frame.size.height+usernameTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [passwordTextField setFrame:CGRectMake(20,fullnameTextField.frame.size.height+fullnameTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [cnfpasswordTextField setFrame:CGRectMake(20,passwordTextField.frame.size.height+passwordTextField.frame.origin.y+30,delegate.windowWidth-40,40)];

    [emailPHLabel setFrame:CGRectMake(20,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+20,delegate.windowWidth-40,20)];
    [usernamePHLabel setFrame:CGRectMake(20,emailTextField.frame.size.height+emailTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [fullnamePHLabel setFrame:CGRectMake(20,usernameTextField.frame.size.height+usernameTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [passwordPHLabel setFrame:CGRectMake(20,fullnameTextField.frame.size.height+fullnameTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [cnfpasswordPHLabel setFrame:CGRectMake(20,passwordTextField.frame.size.height+passwordTextField.frame.origin.y+10,delegate.windowWidth-40,20)];

    
    [registerBtn setFrame:CGRectMake(20,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+20,delegate.windowWidth-40,40)];
    [loginBtn setFrame:CGRectMake(20,registerBtn.frame.size.height+registerBtn.frame.origin.y+10,delegate.windowWidth-40,40)];

    [registerBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
   // [registerBtn.titleLabel setFont:ButtonFont];
   // [loginBtn.titleLabel setFont:ButtonFont];
    [loginBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    
    [registerBtn.layer setCornerRadius:5];
    [loginBtn.layer setCornerRadius:5];
    
    [registerBtn.layer setMasksToBounds:YES];
    [loginBtn.layer setMasksToBounds:YES];
    if (is_iPhoneX) {
        [skipBtn setFrame:CGRectMake(0,45,50,40)];
    }else{
    [skipBtn setFrame:CGRectMake(0,30,40,40)];
    }
    [skipBtn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    
    
//    [skipBtn setTitle:[delegate.languageDict objectForKey:@"skip"] forState:UIControlStateNormal];
    [registerBtn setTitle:[delegate.languageDict objectForKey:@"register"] forState:UIControlStateNormal];
    [loginBtn setTitle:[delegate.languageDict objectForKey:@"already_member_login"] forState:UIControlStateNormal];
    [registerBtn setBackgroundColor:AppThemeColor];
    [descriptionLabel setText:[delegate.languageDict objectForKey:@"startmaking"]];
    [logoTextLabel setText:[delegate.languageDict objectForKey:@"register"]];
    
    
    [fullnameTextField setTag:8];
    [usernameTextField setTag:9];
    [emailTextField setTag:10];
    [passwordTextField setTag:11];
    [cnfpasswordTextField setTag:12];

    [fullnamePHLabel setText:[delegate.languageDict objectForKey:@"fullname"]];
    [usernamePHLabel setText:[delegate.languageDict objectForKey:@"username"]];
    [emailPHLabel setText:[delegate.languageDict objectForKey:@"email"]];
    [passwordPHLabel setText:[delegate.languageDict objectForKey:@"password"]];
    [cnfpasswordPHLabel setText:[delegate.languageDict objectForKey:@"confirmpassword"]];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [fullnameTextField setTextAlignment:NSTextAlignmentRight];
        [usernameTextField setTextAlignment:NSTextAlignmentRight];
        [emailTextField setTextAlignment:NSTextAlignmentRight];
        [passwordTextField setTextAlignment:NSTextAlignmentRight];
        [cnfpasswordTextField setTextAlignment:NSTextAlignmentRight];

        [fullnamePHLabel setTextAlignment:NSTextAlignmentRight];
        [usernamePHLabel setTextAlignment:NSTextAlignmentRight];
        [emailPHLabel setTextAlignment:NSTextAlignmentRight];
        [passwordPHLabel setTextAlignment:NSTextAlignmentRight];
        [cnfpasswordPHLabel setTextAlignment:NSTextAlignmentRight];
}
    loginBtn.contentHorizontalAlignment=UIControlContentHorizontalAlignmentCenter;
    
    [_mainView setContentSize:CGSizeMake(0,loginBtn.frame.size.height+loginBtn.frame.origin.y+100)];
    [skipBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];

    [self settingColorForField];
}

-(void) settingColorForField
{
    [descriptionLabel setFont:[UIFont fontWithName:appFontRegular size:16.0]];
    [logoTextLabel setFont:[UIFont fontWithName:appFontBold size:30.0]];
    [logoTextLabel setTextColor:headercolor];
    [descriptionLabel setTextColor:headercolor];

    [skipBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [skipBtn setTitleColor:headercolor forState:UIControlStateSelected];
    
    
    loginBtn.layer.borderWidth = 1;
    loginBtn.layer.borderColor = AppThemeColor.CGColor;
    [loginBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [loginBtn setTitleColor:AppThemeColor forState:UIControlStateSelected];
    
    [emailTextField setBackgroundColor:[UIColor clearColor]];
    emailTextField.selectedLineColor = lineviewColor;
    emailTextField.placeHolderColor = SignSignupTextColor;
    emailTextField.selectedPlaceHolderColor = SignSignupTextColor;
    emailTextField.textColor = headercolor;
    emailTextField.lineColor = lineviewColor;
    [emailTextField setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    
    [fullnameTextField setBackgroundColor:[UIColor clearColor]];
    fullnameTextField.selectedLineColor = lineviewColor;
    fullnameTextField.placeHolderColor = SignSignupTextColor;
    fullnameTextField.selectedPlaceHolderColor = SignSignupTextColor;
    fullnameTextField.textColor = headercolor;
    fullnameTextField.lineColor = lineviewColor;
    [fullnameTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [usernameTextField setBackgroundColor:[UIColor clearColor]];
    usernameTextField.selectedLineColor = lineviewColor;
    usernameTextField.placeHolderColor = SignSignupTextColor;
    usernameTextField.selectedPlaceHolderColor = SignSignupTextColor;
    usernameTextField.textColor = headercolor;
    usernameTextField.lineColor = lineviewColor;
    [usernameTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [passwordTextField setBackgroundColor:[UIColor clearColor]];
    passwordTextField.selectedLineColor = lineviewColor;
    passwordTextField.placeHolderColor = SignSignupTextColor;
    passwordTextField.selectedPlaceHolderColor = SignSignupTextColor;
    passwordTextField.textColor = headercolor;
    passwordTextField.lineColor = lineviewColor;
    [passwordTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [cnfpasswordTextField setBackgroundColor:[UIColor clearColor]];
    cnfpasswordTextField.selectedLineColor = lineviewColor;
    cnfpasswordTextField.placeHolderColor = SignSignupTextColor;
    cnfpasswordTextField.selectedPlaceHolderColor = SignSignupTextColor;
    cnfpasswordTextField.textColor = headercolor;
    cnfpasswordTextField.lineColor = lineviewColor;
    [cnfpasswordTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [usernamePHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [fullnamePHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [emailPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [passwordPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [cnfpasswordPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];

    [usernamePHLabel setTextColor:graycolor];
    [fullnamePHLabel setTextColor:graycolor];
    [emailPHLabel setTextColor:graycolor];
    [passwordPHLabel setTextColor:graycolor];
    [cnfpasswordPHLabel setTextColor:graycolor];

    
    
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-150)/2, 30, 30)];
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

#pragma mark - Redirect to mainviewController

- (IBAction)skipBtnTapped:(id)sender {
    delegate.tabID = 0;
    welcomeScreen * signupPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:signupPageObj animated:YES completion:nil];

   // [delegate.tabViewControllerObj.tabBarController selectTab:0];
}

#pragma mark - TextField Delegate

-(void) textFieldDidBeginEditing:(UITextField *)textField
{
    if (firstTime)
    {
        
   
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    
    [_mainView setContentOffset:CGPointMake(0,textField.frame.origin.y-kKeyBoardFrame.size.height)];
    }
    else
    {
        firstTime = YES;
    }
    
   /* if (textField.tag==10)
    {
        [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    }
    else if (textField.tag==11)
    {
        [_mainView setFrame:CGRectMake(0,-100,delegate.windowWidth,delegate.windowHeight)];
    }
    else if (textField.tag==12)
    {
        [self.view setFrame:CGRectMake(0,-160,delegate.windowWidth,delegate.windowHeight)];
    }
    else
    {
        [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    }*/
    [UIView commitAnimations];
}


-(void)textFieldDidEndEditing:(UITextField *)textField
{
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    [_mainView setContentOffset:CGPointMake(0,0)];
    [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];


    [UIView commitAnimations];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range
                                                                   withString:string];
    if (textField == fullnameTextField)
    {
        NSCharacterSet *whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        if ([string rangeOfCharacterFromSet:whitespace].location != NSNotFound)
        {
            numberOfSpaces = numberOfSpaces+1;
            if (numberOfSpaces > 1)
            {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"More than one space not allowed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                            }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
         
                return NO;
            }
        }
        else
        {
            numberOfSpaces = 0;
            return YES;
        }
    }
    if (textField == passwordTextField)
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
    if (textField == cnfpasswordTextField)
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
    else if (textField == usernameTextField)
    {
        NSCharacterSet *whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        if ([string rangeOfCharacterFromSet:whitespace].location != NSNotFound)
        {
            numberOfSpaces = numberOfSpaces+1;
            if (numberOfSpaces > 0)
            {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"Space not allowed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                            }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
             
                return NO;
            }
        }
        else
        {
            numberOfSpaces = 0;
            return YES;
        }
    }
    else
    {
        return YES;
    }
    if(textField.tag==8){
        if([delegate.fullnamefilter containsString:string] || string.length==0){
            return resultText.length <= 30;
        }else{
            return false;
        }
    }else if(textField.tag==9){
        if([delegate.usernamefilter containsString:string] || string.length==0){
            return resultText.length <= 30;
        }else{
            return false;
        }
    }
    else{
        return resultText.length <= 50;
    }
    
    return YES;
}

#pragma mark - signup button tapped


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

- (IBAction)signupBtnTapped:(id)sender
{
    [usernameTextField resignFirstResponder];
    [fullnameTextField resignFirstResponder];
    [cnfpasswordTextField resignFirstResponder];
    [passwordTextField resignFirstResponder];
    [emailTextField resignFirstResponder];
    if (fullnameTextField.text==NULL||fullnameTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"fullnamealert"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
    }
    else if(fullnameTextField.text.length <3 || fullnameTextField.text.length >31)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"First name allows atleast 3 to 30 charcters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    
    }
    else if (usernameTextField.text==NULL||usernameTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter the Username"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        


    }
    else if(usernameTextField.text.length <3 || usernameTextField.text.length >31)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Last name allows atleast 3 to 30 charcters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }

    else if (emailTextField.text==NULL||emailTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter valid Email address"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        

    }
    else if (passwordTextField.text==NULL||passwordTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter the password"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        

    }
    else if (passwordTextField.text.length<6)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Password should be in minimum six characters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }
    else if (![delegate validateEmail:emailTextField.text])
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter valid Email address"]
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
        if ([passwordTextField.text isEqualToString:cnfpasswordTextField.text]) {
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
            if ([delegate connectedToNetwork] == NO)
            {
                [delegate networkError];
            }
            else
            {
                
                NSCharacterSet *set = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ0123456789"];
                
                NSString *encodedPassword = [passwordTextField.text stringByAddingPercentEncodingWithAllowedCharacters:set];
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@signup",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                
                  NSString *userUpdate ;
                if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
                    userUpdate =[NSString stringWithFormat:@"%@&user_name=%@&full_name=%@&email=%@&password=%@&country_name=%@&state_name=%@&city_name=%@",restAuth,usernameTextField.text,fullnameTextField.text,emailTextField.text,encodedPassword,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"]];

                }else{
                
                     userUpdate =[NSString stringWithFormat:@"%@&user_name=%@&full_name=%@&email=%@&password=%@",restAuth,usernameTextField.text,fullnameTextField.text,emailTextField.text,encodedPassword];
                }
                
                NSLog(@"SIGNUP request %@",url);
                NSLog(@"SIGNUP request %@",userUpdate);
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
                                if([[responseDictionary objectForKey:@"message"]isEqualToString:@"account has been created, Amazing products are waiting for you, kindly login."])
                                {
                                    
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                                 message:[responseDictionary objectForKey:@"message"]
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                    
                                                                    welcomeScreen * signinPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                                        signinPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
                                                                    
                                                                    [self presentViewController:signinPageObj animated:YES completion:nil];
                                                                    [signinPageObj release];
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];

                                }
                                else
                                {
                                    
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                                 message:[delegate.languageDict objectForKey:@"signup_true_response"]
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                    welcomeScreen * signinPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                                        signinPageObj.modalPresentationStyle = UIModalPresentationFullScreen;

                                                                    
                                                                    [self presentViewController:signinPageObj animated:YES completion:nil];
                                                                    [signinPageObj release];
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
    
                                }
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                            }
                            else if (responseDictionary==nil)
                            {
                                dispatch_async(dispatch_get_main_queue(), ^{

                                NSString * message =@"" ;
                                 message= [delegate.languageDict objectForKey:@"username_already_exists"];
                                passwordTextField.text = @"";
                                cnfpasswordTextField.text = @"";
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                             message:message
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                            }];
                                [alert addAction:yesButton];

                                [self presentViewController:alert animated:YES completion:nil];
                                
                                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                            }
                            else
                            {
                                dispatch_async(dispatch_get_main_queue(), ^{
                                NSString * message =@"" ;
                                if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Sorry, unable to create user, please try again later"]){
                                    message = [delegate.languageDict objectForKey:@"unable_to_create_user"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Email already exists"]){
                                    message= [delegate.languageDict objectForKey:@"email_already_exists"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Username already exists"]){
                                    message= [delegate.languageDict objectForKey:@"username_already_exists"];
                                }else{
                                    message = [responseDictionary objectForKey:@"message"];
                                }
                                
                                    passwordTextField.text = @"";
                                    cnfpasswordTextField.text = @"";
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                                 message:message
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
                        
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                            }
                        }
                    }];
                    [dataTask resume];
                }
        }
        else
        {
            [self showAlertconroll:[delegate.languageDict objectForKey:@"Password and confirm password is not matching"]title:[delegate.languageDict objectForKey:@"error"] tag:0];
        }
    }
    
    
}


#pragma mark - Redirect to login page

- (IBAction)loginBtnTapped:(id)sender
{

    
    SignInFrontPage * signupPageObj = [[SignInFrontPage alloc]initWithNibName:@"SignInFrontPage" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;

    [self presentViewController:signupPageObj animated:YES completion:nil];
    // [self.navigationController pushViewController:signupPageObj animated:YES];
    [signupPageObj release];
//    [self.navigationController pushViewController:signinPageObj animated:YES];
}




-(void) showAlertconroll:(NSString*)message title:(NSString*)title tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: title
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                        }];
   
    [controller addAction: alertAction];
    [self presentViewController: controller animated: YES completion: nil];
}

-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    NSString * subject = [delegate.languageDict objectForKey:@"alert"];
    if (tag==0)
    {
        subject = [delegate.languageDict objectForKey:@"success"];
    }
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                        }];
    
    [controller addAction: alertAction];
    
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}




#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (void)dealloc {
    [_mainView release];
    [descriptionLabel release];
    [termlbl1 release];
    [termlbl2 release];
    [TAC release];
    [PP release];
    [PP release];
   // [super dealloc];
}


@end
