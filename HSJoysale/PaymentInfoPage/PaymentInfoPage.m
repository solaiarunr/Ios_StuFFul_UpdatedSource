//
//  PaymentInfoPage.m
//  HSJoysale
//
//  Created by Roby on 26/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "PaymentInfoPage.h"
#import "ThawaniPaymentPage.h"

@interface PaymentInfoPage ()

@end

@implementation PaymentInfoPage
//@synthesize delegate=_delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication] delegate];
    bank = @"";
    BankId = @"";
    [self initialSetup];
    NSLog(@"RESPONSE %@ ",_razorDict);
    bankselect = -1;
    code = -1;
    [self pickerSetting];
    [bankTable setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];


}

-(void)initialSetup{
//    [super viewDidLoad];
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self loadingIndicator];
    
    //Properties
    [_containerView setFrame:CGRectMake(0, 0, delegate.windowWidth,delegate.windowHeight)];
    
    [_privateKeyLbl setText:[[delegate.languageDict objectForKey:@"bankacholdername"]uppercaseString]];
    [_publicKeyLbl setText:[[delegate.languageDict objectForKey:@"personalnum"]uppercaseString]];
    
    [_countryLbl setText:[[delegate.languageDict objectForKey:@"country"]uppercaseString]];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [_privateKeyLbl setTextAlignment:NSTextAlignmentRight];
        [_publicKeyLbl setTextAlignment:NSTextAlignmentRight];
        [_privateKeyTF setTextAlignment:NSTextAlignmentRight];
        [_publicKeyTF setTextAlignment:NSTextAlignmentRight];
    }
    
    [_privateKeyLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
    [_publicKeyLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
    [_countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
    [_countryTxt setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
    [_privateKeyTF setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
    [_publicKeyTF setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
    
   
    
    UIColor *color = [UIColor grayColor];
    
    _countryTxt.attributedPlaceholder = [[NSAttributedString alloc] initWithString:[delegate.languageDict valueForKey:@"select_country"] attributes:@{NSForegroundColorAttributeName: color}];
    _privateKeyTF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:[delegate.languageDict valueForKey:@"enter_name_sure"] attributes:@{NSForegroundColorAttributeName: color}];
    _publicKeyTF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:[delegate.languageDict valueForKey:@"enter_ph_num"] attributes:@{NSForegroundColorAttributeName: color}];
    
    
    [_privateKeyLbl setTextColor:graycolor];
    [_publicKeyLbl setTextColor:graycolor];
    [_countryLbl setTextColor:graycolor];
    
    
    [_publicKeyTF setPlaceholder:[delegate.languageDict valueForKey:@"enter_ph_num"]];
    [_privateKeyTF setPlaceholder:[delegate.languageDict valueForKey:@"enter_name_sure"]];
    [_countryTxt setPlaceholder:[delegate.languageDict valueForKey:@"select_country"]];
    
     
    [_countryTxt setEnabled:NO];
    
    [_countryTxt setTextColor:BlackTextColor];
    [_privateKeyTF setTextColor:BlackTextColor];
    [_publicKeyTF setTextColor:BlackTextColor];
    
   // [_countryTxt addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    [_contryBtn addTarget:self action:@selector(okButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    
//    if ([delegate.paymentType isEqualToString: @"razor"]) {
//
   _publicKeyTF.text = [_razorDict valueForKey:@"personal_no"];
    _privateKeyTF.text = [_razorDict valueForKey:@"account_holder_name"];
    NSString*countrycode = [_razorDict valueForKey:@"bank_countrycode"];
    bankidcode = [_razorDict valueForKey:@"bank_id"];
    
    
    if ([[_razorDict valueForKey:@"bank_countrycode"] isEqual: @""]){
        code = -1;
        [_bankView setHidden:YES];
        
        
        
    } else {
        code = [countrycode intValue];
        for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"countrybank"] count];i++){
            NSString*countryselect = [NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:i]objectForKey:@"country_id"]];
            
            if ([countrycode isEqual:countryselect]){
                _countryTxt.text = [[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:i]objectForKey:@"country_name"];
              
            }else{
              // _countryTxt.text = @"Select Country";
            }
        }
        
   //   _countryTxt.text = [[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:code]objectForKey:@"country_name"];
        
        [self banktable:[NSString stringWithFormat:@"%@",[_razorDict valueForKey:@"bank_countrycode"]]];
        
        [_bankView setHidden:YES];
//        [bankTable reloadData];
    }
    
    
//    [BankNamesTableview setFrame:CGRectMake(0, <#CGFloat y#>, <#CGFloat width#>, <#CGFloat height#>)]
    
    UIView *saveview = [[UIView alloc]init];
    if (is_iPhoneX) {
        [bankTable setFrame:CGRectMake(0, 250, delegate.windowWidth, delegate.windowHeight-240-250)];
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-230, delegate.windowWidth, 230)];
    }else{
        [bankTable setFrame:CGRectMake(10, 250, delegate.windowWidth, delegate.windowHeight-200-250)];
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-190, delegate.windowWidth, 190)];
    }
    [saveview setBackgroundColor:whitecolor];
    [self.view addSubview:saveview];
    
    
    UILabel * usernameLable = [[[UILabel alloc]init]autorelease];
    [usernameLable setText:[delegate.languageDict objectForKey:@"powered"]];
    [usernameLable setFont:[UIFont fontWithName:appFontRegular size:13]];
    [usernameLable setTextAlignment:NSTextAlignmentLeft];
    [usernameLable setNumberOfLines:1];
    [usernameLable setTextColor:headercolor];
    [usernameLable setFrame:CGRectMake(10,18,usernameLable.intrinsicContentSize.width,13)];
    [usernameLable setBackgroundColor:clearcolor];
    [saveview addSubview:usernameLable];
    
    UILabel * detaislLable = [[[UILabel alloc]init]autorelease];
    
//   NSString * detailskevin = [NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"kevindetails"]];
    
   
    
    
    
//    NSString * urlconvert = [detailskevin componentsSeparatedByString: @"of"];
//    NSString* PaymentID = [urlconvert objectAtIndex: 1];
    
    

   
   
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:[delegate.languageDict objectForKey:@"kevindetails"]];
  
//    [text addAttribute: NSForegroundColorAttributeName value: AppThemeColor range: NSMakeRange(126, 14)];
   
    [detaislLable setAttributedText: text];
    
    
   
    //[detaislLable setText:[delegate.languageDict objectForKey:@"kevindetails"]];
    [detaislLable setFont:[UIFont fontWithName:appFontRegular size:10]];
    [detaislLable setTextAlignment:NSTextAlignmentLeft];
    [detaislLable setNumberOfLines:2];
   // [detaislLable setTextColor:headercolor];
    [detaislLable setFrame:CGRectMake(10,35,delegate.windowWidth-20,25)];
    [detaislLable setBackgroundColor:clearcolor];
    [saveview addSubview:detaislLable];
    
    
    UIButton *detailsBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [detailsBtn setBackgroundColor:clearcolor];
    [detailsBtn setTag:1000];
    [detailsBtn setFrame:CGRectMake(10,35,delegate.windowWidth-20,25)];
    [detailsBtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    
    detailsBtn.layer.masksToBounds=YES;
    detailsBtn.layer.cornerRadius=5;
    [detailsBtn setTitleColor:clearcolor forState:UIControlStateNormal];
    [detailsBtn addTarget:self action:@selector(DetailsBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [saveview addSubview:detailsBtn];
    
    
    
    UIImageView * userImageView = [[[UIImageView alloc]init]autorelease];
    [userImageView setFrame:CGRectMake(usernameLable.intrinsicContentSize.width + 10,5,100,25)];
    [userImageView setImage:[UIImage imageNamed:@"Kevin_logo.png"]];
    
    [userImageView setContentMode:UIViewContentModeScaleAspectFill];
    //userImageView.layer.cornerRadius = 5;
    userImageView.layer.masksToBounds=YES;
    [userImageView setBackgroundColor:clearcolor];
    [saveview addSubview:userImageView];
    
    UIView *savebtnview = [[UIView alloc]init];
    [savebtnview setFrame:CGRectMake(0,70,delegate.windowWidth, 80)];
    [savebtnview setBackgroundColor:whitecolor];
    [saveview addSubview:savebtnview];
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [saveBtn setBackgroundColor:AppThemeColor];
    [saveBtn setTag:1000];
    [saveBtn.titleLabel setFont:ButtonFont];
    [saveBtn setFrame:CGRectMake(10,10,delegate.windowWidth-20,40)];
    [saveBtn setTitle:[delegate.languageDict objectForKey:@"continue"] forState:UIControlStateNormal];
    [saveBtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    saveBtn.layer.masksToBounds=YES;
    saveBtn.layer.cornerRadius=5;
    [saveBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(confirmBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    
    
    
    
    [savebtnview addSubview:saveBtn];
    
  //  [saveBtn setHidden:YES];
    
    //Function
    [self barButtonFunction];
}

//add

-(void) redirecttoCheckouts:(NSString*)frompages {
    pagefroms=frompages;
}

#pragma mark - NavigationItems

- (void)textFieldDidChange:(UITextField *)textField {
   
   
}

- (void)okButtonTapped:(UIButton *)sender {

    [self.view endEditing:YES];
//    [bankTable reloadData];
    [pickerview setFrame:CGRectMake(0,delegate.windowHeight-304,delegate.windowWidth, 270)];
    [myPickerView setFrame:CGRectMake(0, 44, delegate.windowWidth, 150)];
    [PickerBGView setHidden:NO];
}


-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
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
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
//    if ([delegate.paymentType isEqualToString: @"razor"]) {
//
//    [titleLabel setText:[delegate.languageDict objectForKey:@"razor_details"]];
//    }
//    else {
        [titleLabel setText:[delegate.languageDict objectForKey:@"Bank_Details"]];

//    }
//    [titleLabel setTextColor:headertitle];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-110,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [titleLabel setBackgroundColor:clearcolor];
    
    
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

-(void) DetailsBtnTapped
{
//    ThawaniPaymentPage *paymentViewController = [[ThawaniPaymentPage alloc] initWithNibName:@"ThawaniPaymentPage" bundle:nil];
//    paymentViewController.titlelbl = @"terms";
//
//
//        paymentViewController.urlContent = @"https://www.kevin.eu/docs/EN/terms-and-conditions/";
//
//        [self.navigationController pushViewController:paymentViewController animated:false];
    
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://www.kevin.eu/docs/EN/terms-and-conditions/"]];
    
}


-(void) confirmBtnTapped
{
    NSString * message =@"";
    if (_privateKeyTF.text.length==0)
       {
           message =[delegate.languageDict objectForKey:@"Enter_Bank_Account_holder_name"];
       }
       else if (_publicKeyTF.text.length==0)
       {
           message =[delegate.languageDict objectForKey:@"Enter_Personal_name"];
       } else if (_countryTxt.text.length==0)
       {
           message =[delegate.languageDict objectForKey:@"select_country"];
       }
       else if ([bank isEqual:@""])
       {
           message =[delegate.languageDict objectForKey:@"selectBank"];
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
       
       else {
           
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
           NSString *urlString = [NSString stringWithFormat:@"%@addkevinpaymentdetails",restSiteURL];
           NSURL *url = [NSURL URLWithString:urlString];
           NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&account_holder_name=%@&personal_no=%@&bank_account_name=%@&bank_account_number=%@&country_id=%@&country_name=%@&bank_id=%@&Bank_name=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"], _privateKeyTF.text,_publicKeyTF.text,bank,@"",@"",@"",@"",@""];
           
          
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
                          NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                                   NSString *urlString = [NSString stringWithFormat:@"%@linkbankkevin",restSiteURL];
                                   NSURL *url = [NSURL URLWithString:urlString];
                               NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&bankid=%@&bankname=%@&deviceid=%@&countrycode=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],BankId,bank,[[NSUserDefaults standardUserDefaults] valueForKey:@"DToken"],countryID];
                                   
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
                                              // dispatch_async(dispatch_get_main_queue(), ^{
                                               dispatch_async(dispatch_get_main_queue(), ^{
                                                   
                                                   [self stopLoading];
                                               ThawaniPaymentPage *paymentViewController = [[ThawaniPaymentPage alloc] initWithNibName:@"ThawaniPaymentPage" bundle:nil];
                                                   paymentViewController.titlelbl = @"Bankdetails";
                                               //add
                                                   [paymentViewController redirecttoCheckouts:@"paymentinfo"];

                                                   paymentViewController.urlContent = [responseDictionary objectForKey:@"url"];
                                                  
                                               
                                               [self.navigationController pushViewController:paymentViewController animated:false];
                                       
                                              });
                                               

                                           }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                                               [self stopLoading];
                                            //   [HSUtility adminDisable];
                                               
                                           }else
                                           {
                                               [self stopLoading];
                                              
                                           }
                                       }
                                   }];
                                   [dataTask resume];
                         
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                       [self stopLoading];
                    //   [HSUtility adminDisable];
                       
                   }else
                   {
                       [self stopLoading];
                      
                   }
               }
           }];
           [dataTask resume];
            }
        }
  
}



//
//
//    if(![message isEqualToString:@""]){
//        [self showAlertconroll:message tag:0 subject:[delegate.languageDict objectForKey:@"alert"]];
//    }
//    else
//    {
//        [self.view endEditing:YES];
//        if ([delegate connectedToNetwork] == NO)
//        {
//            [delegate networkError];
//        }
//        else{
//
//
//
//            if ([delegate.paymentType isEqualToString: @"razor"]) {
//            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
//            NSString *urlString = [NSString stringWithFormat:@"%@addrazordetails",restSiteURL];
//            NSURL *url = [NSURL URLWithString:urlString];
//            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&razor_privatekey=%@&razor_publickey=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],_privateKeyTF.text,_publicKeyTF.text];
//
//            //create the Method "GET" or "POST"
//            [urlRequest setHTTPMethod:@"POST"];
//            [urlRequest setURL:url];
//            //Convert the String to Data
//            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
//
//            //Apply the data to the body
//            [urlRequest setHTTPBody:data1];
//
//            NSURLSession *session = [NSURLSession sharedSession];
//            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
//                if(data!=nil){
//                    NSError *parseError = nil;
//                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
//
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
//                        {
//
//                            [self.delegate updatedsuccessfully];
//
//                            [self showAlertconroll:[delegate.languageDict objectForKey:@"razor_details_success"] tag:10 subject:[delegate.languageDict objectForKey:@"success"]];
//
//
//
//                        }
//                        else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                            [HSUtility adminDisable];
//                        }
//                        else{
//                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Something Went wrong, Try again later"] tag:5 subject:[delegate.languageDict objectForKey:@"alert"]];
//
//                        }
//
//                    });
//                }
//            }];
//            [dataTask resume];
//            }
//           else //stripe
//            {
//            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
//            NSString *urlString = [NSString stringWithFormat:@"%@addstripedetails",restSiteURL];
//            NSURL *url = [NSURL URLWithString:urlString];
//            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&stripe_privatekey=%@&stripe_publickey=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],_privateKeyTF.text,_publicKeyTF.text];
//
//            //create the Method "GET" or "POST"
//            [urlRequest setHTTPMethod:@"POST"];
//            [urlRequest setURL:url];
//            //Convert the String to Data
//            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
//
//            //Apply the data to the body
//            [urlRequest setHTTPBody:data1];
//
//            NSURLSession *session = [NSURLSession sharedSession];
//            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
//                if(data!=nil){
//                    NSError *parseError = nil;
//                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
//
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
//                        {
//
//                            [self.delegate updatedsuccessfully];
//
//                            [self showAlertconroll:[delegate.languageDict objectForKey:@"stripe_details_success"] tag:10 subject:[delegate.languageDict objectForKey:@"success"]];
//
//
//
//                        }
//                        else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                            [HSUtility adminDisable];
//                        }
//                        else{
//                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Something Went wrong, Try again later"] tag:5 subject:[delegate.languageDict objectForKey:@"alert"]];
//
//                        }
//
//                    });
//                }
//            }];
//            [dataTask resume];
//            }
//        }
//    }
//}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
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

#pragma mark - PickerView Initalization



-(void) pickerSetting
{
   // pickerSelectedIndex=9;
    
    PickerBGView =[[UIView alloc]init];
    [PickerBGView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-80)];
    [PickerBGView setBackgroundColor:clearcolor];
    [self.view addSubview:PickerBGView];
    
    UIButton * hidePickerBtn = [[[UIButton alloc] init] autorelease];
    [hidePickerBtn setBackgroundImage:[UIImage imageNamed:@"transparentBtn.png"] forState:UIControlStateNormal];
    [hidePickerBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, PickerBGView.frame.size.height-200)];
    [hidePickerBtn addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [PickerBGView addSubview:hidePickerBtn];
    
    pickerview=[[UIView alloc]init];
    [pickerview setFrame:CGRectMake(0,PickerBGView.frame.size.height-250,delegate.windowWidth, 250)];
    [pickerview setBackgroundColor:whitecolor];
    [PickerBGView addSubview:pickerview];
    
    CGRect pickerFrame=CGRectMake(0, 44, delegate.windowWidth, 206);
    myPickerView=[[UIPickerView alloc]initWithFrame:pickerFrame];
    [myPickerView setBackgroundColor:clearcolor];
    myPickerView.delegate=self;
    if (!isAboveiOSVersion7)
    {
        myPickerView.showsSelectionIndicator = YES;
    }
    [pickerview addSubview:myPickerView];
    
    
    UIToolbar *toolBar=[[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,self.view.bounds.size.width, 44)]autorelease];
    [toolBar sizeToFit];
    toolBar.translucent=NO;
    toolBar.barTintColor=AppThemeColor;
    
    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    [toolBar setItems:[NSArray arrayWithObjects:spacer,doneButton, nil]animated:NO];
    [cancelButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                          [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                          whitecolor, NSForegroundColorAttributeName,
                                          nil] forState:UIControlStateNormal];
    [doneButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                        [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                        whitecolor, NSForegroundColorAttributeName,
                                        nil] forState:UIControlStateNormal];
   // [doneButton addTarget:self action:@selector(countryBTnTApped) forControlEvents:UIControlEventTouchUpInside];
    [pickerview addSubview:toolBar];
    [PickerBGView setHidden:YES];
}

#pragma mark  Picker View Data source
-(NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView{
    return 1;
}

-(NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component{
    
    return [[delegate.addcategoryFilterDict objectForKey:@"countrybank"]count];
}

#pragma mark  Picker View Delegate

-(void)pickerView:(UIPickerView *)pickerView didSelectRow: (NSInteger)row inComponent:(NSInteger)component{
//    _countryTxt.text = pickerSelectedIndex;
    
    pickerSelectedIndex = (int)row;
}

- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(UIView *)view{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, pickerView.frame.size.width, 80)];
    label.backgroundColor = [UIColor whiteColor];
    label.textColor = headercolor;
    [label setTextAlignment:NSTextAlignmentCenter];
    label.font = [UIFont fontWithName:appFontRegular size:18];
    label.text = [NSString stringWithFormat:@" %@", [[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:row]objectForKey:@"country_name"]];
    
//    label.text = [NSString stringWithFormat:@" %@", [[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:row]objectForKey:@"symbol"]];
    return label;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:
(NSInteger)row forComponent:(NSInteger)component
{
    return [[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:row]objectForKey:@"symbol"];
}

-(void)cancel
{
    [self.view endEditing:YES];
    [PickerBGView setHidden:YES];
}

-(void)done
{

    NSLog(@"pickerSelectedIndex:%d",pickerSelectedIndex);
    NSLog(@"addcategoryFilterDict country:%@",[delegate.addcategoryFilterDict objectForKey:@"country"]);
    NSLog(@"pickerSelectedIndex:%@",[[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]);
    
    _countryTxt.text = [[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"];
    countryID = [[[delegate.addcategoryFilterDict objectForKey:@"countrybank"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_id"];
    
    [delegate.BankDetailArray removeAllObjects];
    [bankTable reloadData];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getbankkevin",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&country_code=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],countryID];
    NSLog(@"URL:%@",url);
    NSLog(@"Params : %@",userUpdate);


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

            NSArray * resultArray = [[NSArray alloc] init];
            resultArray = [responseDictionary valueForKey:@"result"];
            NSLog(@"RESPONSE %@ ",responseDictionary);
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {
                    
                    [delegate.BankDetailArray removeAllObjects];
                    [delegate.BankDetailArray addObjectsFromArray:
                        [delegate.defensiveClassObj bankParsing:[responseDictionary objectForKey:@"result"]]];
                    
                    if (delegate.BankDetailArray.count > 0) {
                        NSLog(@"BANKIDDDD %@ ",
                              [[delegate.BankDetailArray objectAtIndex:0] objectForKey:@"imageUri"]);
                    } else {
                        NSLog(@"BANKIDDDD: No bank details found");
                    }
                    
                    [bankTable setSeparatorStyle:UITableViewCellSeparatorStyleNone];
                    [bankTable reloadData];
                    [_bankView setHidden:YES];
                }
                else if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"error"]) {
                    // handle error case
                }
                else {
                    [self showAlertconroll:[delegate.languageDict objectForKey:@"Something Went wrong, Try again later"]
                                       tag:5
                                   subject:[delegate.languageDict objectForKey:@"alert"]];
                }
            });

        }
    }];
    [dataTask resume];
 
//    [tempaddressDetailArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]]];
//    [tempaddressDetailArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%@-%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_id"],[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]]];

    [PickerBGView setHidden:YES];
    
}


-(void)banktable : (NSString *)ID {
    if([ID isEqualToString:@"(null)"]){
        
    }else{
    
    [delegate.BankDetailArray removeAllObjects];

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getbankkevin",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&country_code=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],ID];
    countryID = ID;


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
            NSLog(@"response",data);
            NSLog(@"response",response);
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];

            NSArray * resultArray = [[NSArray alloc] init];
            resultArray = [responseDictionary valueForKey:@"result"];
            NSLog(@"RESPONSE %@ ",responseDictionary);
            
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                   // NSLog(@"BANKIDDDD %@ ",[responseDictionary objectForKey:@"result"]);
                    [delegate.BankDetailArray removeAllObjects];
                    [delegate.BankDetailArray addObjectsFromArray:[delegate.defensiveClassObj bankParsing:[responseDictionary objectForKey:@"result"]]];
                    NSLog(@"BANKIDDDD %@ ",[[delegate.BankDetailArray objectAtIndex:0]objectForKey:@"imageUri"]);
                    [bankTable reloadData];
                  //  [delegate.BankDetailArray addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                    [_bankView setHidden:YES];

                 
                }
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    //[HSUtility adminDisable];
                }
                else{
                    [self showAlertconroll:[delegate.languageDict objectForKey:@"Something Went wrong, Try again later"] tag:5 subject:[delegate.languageDict objectForKey:@"alert"]];

                }

            });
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

#pragma mark - TableViewDatasource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 80;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    return delegate.BankDetailArray.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath1:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:clearcolor];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,80)];
    
    UIImageView * userImageView = [[[UIImageView alloc]init]autorelease];
    
    [userImageView setFrame:CGRectMake(25,8,150,50)];
    [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"imageUri"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];

    [userImageView setContentMode:UIViewContentModeScaleAspectFill];
    userImageView.layer.cornerRadius = 25;
    userImageView.layer.masksToBounds=YES;
    [userImageView setBackgroundColor:whitecolor];
    [contentview addSubview:userImageView];
    
    
    NSString*bankselectid =  [NSString stringWithFormat:@"%@",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"id"]];
    if ([bankidcode isEqual: bankselectid]){
      //  bankselect = (int)indexPath.row;
        UIView * selectedplan = [[[UIView alloc] init] autorelease];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 60)];
        }else{
            [selectedplan setFrame:CGRectMake(0, 0, 5, 60)];
        }
        [selectedplan setBackgroundColor:AppThemeColor];
        [contentview addSubview:selectedplan];
        
    }
    
  
    if(bankselect==indexPath.row){
        UIView * selectedplan = [[[UIView alloc] init] autorelease];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 60)];
        }else{
            [selectedplan setFrame:CGRectMake(0, 0, 5, 60)];
        }
        [selectedplan setBackgroundColor:AppThemeColor];
        [contentview addSubview:selectedplan];
    }
    
    
    [cell.contentView addSubview:contentview];

    return cell;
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
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:clearcolor];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,80)];
    
    UIImageView * userImageView = [[[UIImageView alloc]init]autorelease];
    
    [userImageView setFrame:CGRectMake(25,8,150,50)];
    [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"imageUri"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];

    [userImageView setContentMode:UIViewContentModeScaleAspectFill];
    userImageView.layer.cornerRadius = 25;
    userImageView.layer.masksToBounds=YES;
    [userImageView setBackgroundColor:whitecolor];
    [contentview addSubview:userImageView];
    
    
    NSString*bankselectid =  [NSString stringWithFormat:@"%@",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"id"]];
    if ([bankidcode isEqual: bankselectid]){
      //  bankselect = (int)indexPath.row;
        UIView * selectedplan = [[[UIView alloc] init] autorelease];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 60)];
        }else{
            [selectedplan setFrame:CGRectMake(0, 0, 5, 60)];
        }
        [selectedplan setBackgroundColor:AppThemeColor];
        [contentview addSubview:selectedplan];

    }


    if(bankselect==indexPath.row){
        UIView * selectedplan = [[[UIView alloc] init] autorelease];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 60)];
        }else{
            [selectedplan setFrame:CGRectMake(0, 0, 5, 60)];
        }
        [selectedplan setBackgroundColor:AppThemeColor];
        [contentview addSubview:selectedplan];
    }
    
    
    [cell.contentView addSubview:contentview];

    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    
    NSLog(@"BAnkId %@ ",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"id"]);
    BankId = [[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"id"];
    bank = [[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"name"];
    NSLog(@"BAnkId %@ ",[[delegate.BankDetailArray objectAtIndex:indexPath.row]objectForKey:@"name"]);
    bankidcode =  @"";
    bankselect = (int)indexPath.row;
    [bankTable reloadData];
    
    
}


- (void)dealloc {
    [_containerView release];
    [_privateKeyTF release];
    [_publicKeyLbl release];
    [_publicKeyTF release];
    [_countryLbl release];
    [_countryTxt release];
    [_bankView release];
    [_contryBtn release];
    [bankTable release];
    [super dealloc];
}
@end
