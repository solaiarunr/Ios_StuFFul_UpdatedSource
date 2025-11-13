//
//  ChangePassword.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 17/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//


/*
 * Change Password for login User
 * Profile page> setting > change Password.
 * once password changed successfully redirect to edit profile
 */
#import "ChangePassword.h"

@interface ChangePassword ()

@end

@implementation ChangePassword

- (void)viewDidLoad {
    [super viewDidLoad];
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    [self loadingIndicator];
    //Properties
    [changepasswordView setFrame:CGRectMake(0, 0, delegate.windowWidth, changepasswordView.frame.size.height)];
    [showSecureTextBtn setHidden:YES];
    [oldPswdLabel setText:[delegate.languageDict objectForKey:@"currentpassword"]];
    
    [newPswdLabel setText:[delegate.languageDict objectForKey:@"newpassword"]];
    [reenterPswdLabel setText:[delegate.languageDict objectForKey:@"confirmpassword"]];
    [showSecureTextBtn setTitle:[delegate.languageDict objectForKey:@"show"] forState:UIControlStateNormal];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [currentPasswordTField setTextAlignment:NSTextAlignmentRight];
        [newPasswordTField setTextAlignment:NSTextAlignmentRight];
        [cofirmPasswordTField setTextAlignment:NSTextAlignmentRight];
        [oldPswdLabel setTextAlignment:NSTextAlignmentRight];
        [reenterPswdLabel setTextAlignment:NSTextAlignmentRight];
        [newPswdLabel setTextAlignment:NSTextAlignmentRight];
        [showSecureTextBtn setFrame:CGRectMake(5, showSecureTextBtn.frame.origin.y, showSecureTextBtn.frame.size.width, showSecureTextBtn.frame.size.height)];
        [newPasswordTField setFrame:CGRectMake(showSecureTextBtn.frame.origin.x+showSecureTextBtn.frame.size.width, newPasswordTField.frame.origin.y, delegate.windowWidth-(showSecureTextBtn.frame.size.width+10), newPasswordTField.frame.size.height)];
    }
    
    [currentPasswordTField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [newPasswordTField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [cofirmPasswordTField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [showSecureTextBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [oldPswdLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [reenterPswdLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [newPswdLabel setFont:[UIFont fontWithName:appFontRegular size:17]];

    UIView *saveview = [[UIView alloc]init];
    if (is_iPhoneX) {
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80)];
    }else{
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-125, delegate.windowWidth, 65)];
    }
    [saveview setBackgroundColor:whitecolor];
    [self.view addSubview:saveview];
    
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [saveBtn setBackgroundColor:AppThemeColor];
    [saveBtn setTag:1000];
    [saveBtn.titleLabel setFont:ButtonFont];
    [saveBtn setFrame:CGRectMake(10,10,delegate.windowWidth-20,40)];
    [saveBtn setTitle:[delegate.languageDict objectForKey:@"save"] forState:UIControlStateNormal];
    [saveBtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    saveBtn.layer.masksToBounds=YES;
    saveBtn.layer.cornerRadius=5;
    [saveBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(confirmBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [saveview addSubview:saveBtn];
    
    //Function
    [self barButtonFunction];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - NavigationItems

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

          bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

          bottomBorder.backgroundColor = navbor.CGColor;
            [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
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
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"changepassword"]];
    [titleLabel setTextColor:BlackTextColor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-110,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [titleLabel setBackgroundColor:clearcolor];
    
   
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - TextField Delegates

-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{

    if (textField.tag == 2) {
        showSecureTextBtn.hidden = NO;
    }
    return YES;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    
    if (textField.tag == 2) {
        if (textField.text.length == 0) {
            showSecureTextBtn.hidden = YES;
        }else{
            showSecureTextBtn.hidden = NO;
        }
    }
    if (textField.text.length >= 6)
    {
    }
    else{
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
}

#pragma mark - Show/hide password

- (IBAction)showSecureTextBtnTapped:(id)sender {
    [newPasswordTField resignFirstResponder];
    if([showSecureTextBtn.titleLabel.text isEqual:[delegate.languageDict objectForKey:@"show"]]){
        [showSecureTextBtn setTitle:[delegate.languageDict objectForKey:@"hide"] forState:UIControlStateNormal];
        newPasswordTField.secureTextEntry=NO;
    }else{
        [showSecureTextBtn setTitle:[delegate.languageDict objectForKey:@"show"] forState:UIControlStateNormal];
        newPasswordTField.secureTextEntry=YES;
    }
}

#pragma mark - ChangePasswordBtnTapped

-(void) confirmBtnTapped
{
    NSString * message =@"";
    
    if (currentPasswordTField.text.length==0)
    {
        message =[delegate.languageDict objectForKey:@"Please enter current password"];
    }
    else if (newPasswordTField.text.length==0)
    {
        message =[delegate.languageDict objectForKey:@"Please enter new password"];
    }
    else if (![cofirmPasswordTField.text isEqualToString:newPasswordTField.text])
    {
        message =[delegate.languageDict objectForKey:@"Please check the password and try again"];
    }
    else if (currentPasswordTField.text.length<6)
    {
        message =[delegate.languageDict objectForKey:@"Password should be in minimum six characters"];
    }
    
    if(![message isEqualToString:@""]){
                [self showAlertconroll:message tag:0 subject:[delegate.languageDict objectForKey:@"alert"]];
    }
    else
    {
        [self.view endEditing:YES];
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }
        else{
            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@changepassword",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&old_password=%@&new_password=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],currentPasswordTField.text,newPasswordTField.text];
                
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
        
                            dispatch_async(dispatch_get_main_queue(), ^{
                                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                                {
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"password_changed_successfully"] tag:10 subject:[delegate.languageDict objectForKey:@"success"]];
                                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                    [HSUtility adminDisable];
                                }
                                else
                                {
                                    if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Old Password and new password are same, Please enter different one!"]){
                                        [self showAlertconroll:[delegate.languageDict objectForKey:@"old_password_and_new_password_are_same"] tag:0 subject:[delegate.languageDict objectForKey:@"failed"]];
                                    }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Old Password Incorrect"]){
                                        [self showAlertconroll:[delegate.languageDict objectForKey:@"old_password_incorrect"] tag:0 subject:[delegate.languageDict objectForKey:@"failed"]];
                                    }else{
                                        [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:0 subject:[delegate.languageDict objectForKey:@"failed"]];
                                    }
                                }
                            });
                        }
                }];
                [dataTask resume];
            
        }
    }
}

#pragma mark - ShowAlert

-(void) showAlertconroll:(NSString*)message tag:(int)tag subject:(NSString*)subject
{
    
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:message
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    if (tag == 10){
                                        [self.navigationController popViewControllerAnimated:YES];
                                    }
                                }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];


}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view bringSubviewToFront:_multiColorLoader];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    //        [delegate.window setUserInteractionEnabled:NO];
}

-(void) stopLoading
{
    //    [delegate.window setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [changepasswordView release];
    [showSecureTextBtn release];
    [oldPswdLabel release];
    [newPswdLabel release];
    [reenterPswdLabel release];
    [super dealloc];
}

@end
