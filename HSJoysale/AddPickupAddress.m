//
//  AddEditAddress.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 22/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "AddPickupAddress.h"
#import "CheckoutPage.h"
#import "selectShipping.h"
#import "ItemDetailPage.h"
@interface AddPickupAddress ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end

@implementation AddPickupAddress

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    tempaddressDetailArray = [[NSMutableArray alloc] init];
    
    // Register notification when the keyboard will be hide
//    [[NSNotificationCenter defaultCenter] addObserver:self
//                                             selector:@selector(keyboardWillShow:)
//                                                 name:UIKeyboardWillShowNotification
//                                               object:nil];
//    [[NSNotificationCenter defaultCenter] addObserver:self
//                                             selector:@selector(keyboardWillHide:)
//                                                 name:UIKeyboardWillHideNotification
//                                               object:nil];
//
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];

    //Properties
    
    if([type isEqualToString:@"new"] || type==nil){
        [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, 100)];
        [footerView setFrame:CGRectMake(0, MainView.frame.size.height-50, delegate.windowWidth, 55)];
        [MainView addSubview:footerView];
    }else{
//        [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    }
    [trackTableview setHidden:NO];
    [MainView setBackgroundColor:BackGroundColor];
    [trackTableview reloadData];
    [trackTableview setBackgroundColor:BackGroundColor];
    saveBtn.titleLabel.font = ButtonFont;
    [saveBtn setTitle:[delegate.languageDict objectForKey:@"continue"] forState:UIControlStateNormal];
    [saveBtn.titleLabel setAdjustsFontSizeToFitWidth:YES];
    [backBtn setEnabled:YES];
    [saveBtn setBackgroundColor:AppThemeColor];
    [saveBtn.layer setCornerRadius:3];
    [saveBtn.layer setMasksToBounds:YES];
    
   

    toolBarnumber=[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,self.view.bounds.size.width, 44)];
    [toolBarnumber sizeToFit];
    toolBarnumber.translucent=NO;
    toolBarnumber.barTintColor=AppThemeColor;
    
    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(donenumberpad)];
    [toolBarnumber setItems:[NSArray arrayWithObjects:spacer,doneButton, nil]animated:NO];
    [cancelButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                          [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                          whitecolor, NSForegroundColorAttributeName,
                                          nil] forState:UIControlStateNormal];
    [doneButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                        [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                        whitecolor, NSForegroundColorAttributeName,
                                        nil] forState:UIControlStateNormal];

    
    status = @"";
    if([addressDetailArray count]!=0){
        
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_full_name"]];//nickname
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_country"]];//country
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_point_operator"]];//phone
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_point"]]; //pickupPointoperator
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_phone"]];
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_countrycode"]];
       [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_shippingid"]];
        [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"defaultshipping"]];
        
        //pickupPointoperato

    }else{
        [tempaddressDetailArray addObject:@""];//nickname
        [tempaddressDetailArray addObject:@""];//name
        [tempaddressDetailArray addObject:@""];//address1
        [tempaddressDetailArray addObject:@""];//address2
        [tempaddressDetailArray addObject:@""];//city
        [tempaddressDetailArray addObject:@""];//countrycode
        [tempaddressDetailArray addObject:@""];//shippinid
        [tempaddressDetailArray addObject:@""];//defaultshiping
    }
    //Function call
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self defaultDataParsing];
    [self pickerSetting];
    [super viewDidLoad];
}

#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    [self setNeedsStatusBarAppearanceUpdate];

    @try {
        
        if (is_iPhoneX) {
            if([type isEqualToString:@"edit"]){
                footerView.frame = CGRectMake(0, delegate.windowHeight-150, delegate.windowWidth, 80);
            }else{
            footerView.frame = CGRectMake(0, delegate.windowHeight-210, delegate.windowWidth, 80);
            }
            saveBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);

            [MainView addSubview:footerView];
        }else {
            
        }
        //Appearance
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        [self.navigationController setNavigationBarHidden:NO];
        [backBtn setEnabled:YES];
    } @catch (NSException *exception) {
        
    } @finally {
        [tempaddressDetailArray removeAllObjects];
        if([addressDetailArray count]!=0){
            
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_full_name"]];//nickname
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_country"]];//country
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_point_operator"]];//phone
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_point"]]; //pickupPointoperator
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_phone"]];
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_countrycode"]];
           [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"pickup_shippingid"]];
            [tempaddressDetailArray addObject:[[addressDetailArray objectAtIndex:0] objectForKey:@"defaultshipping"]];
            
            
            //pickupPointoperato

        }else{
            [tempaddressDetailArray addObject:@""];//nickname
            [tempaddressDetailArray addObject:@""];//name
            [tempaddressDetailArray addObject:@""];//address1
            [tempaddressDetailArray addObject:@""];//address2
            [tempaddressDetailArray addObject:@""];//city
            [tempaddressDetailArray addObject:@""];//countrycode
            [tempaddressDetailArray addObject:@""];//shippinid
            [tempaddressDetailArray addObject:@""];//default
            
        }
        [trackTableview reloadData];
    }

}
//add
- (void) viewAppearance
{
    [self.tabBarController.tabBar setHidden:YES];
    self.hidesBottomBarWhenPushed = true;
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+150)];
    [self.view release];
}
#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    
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
        negativeSpacer.width = -10;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titlenamelbl = [[[UILabel alloc]init]autorelease];
    if([type isEqualToString:@"new"])
        [titlenamelbl setText:[delegate.languageDict objectForKey:@"addaddress"]];
    else
        [titlenamelbl setText:[delegate.languageDict objectForKey:@"editaddress"]];
    [titlenamelbl setTextColor:[UIColor blackColor]];
    [titlenamelbl setBackgroundColor:clearcolor];
    [titlenamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titlenamelbl setFrame:CGRectMake(backBtn.frame.origin.x+backBtn.frame.size.width,5,delegate.windowWidth-100,34)];
    [titlenamelbl setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titlenamelbl];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

-(void) backBtnClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoadig
{
    dispatch_async(dispatch_get_main_queue(), ^{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    });
}
-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
    });
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 68;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if([tempaddressDetailArray count]!=0){
        return 5;
    }else{
        return 0;
    }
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 60)];
    
    UILabel * titlelbl = [[[UILabel alloc] init] autorelease];
    [titlelbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [titlelbl setTextColor:filterHeadercolor];
    [titlelbl setFrame:CGRectMake(10, 5, delegate.windowWidth-40, 20)];
    [contentView addSubview:titlelbl];

    UITextField * textfield = [[[UITextField alloc] init] autorelease];
    [textfield setFont:[UIFont fontWithName:appFontRegular size:16]];
    [textfield setTextColor:headercolor];
    [textfield setDelegate:self];
    [textfield setFrame:CGRectMake(10, 30, delegate.windowWidth-40, 20)];
    [contentView addSubview:textfield];
    
    if(indexPath.row==0){
        [titlelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"addressname"] uppercaseString]]];
        [textfield setPlaceholder:[delegate.languageDict valueForKey:@"Enter your name"]];
        [textfield setText:[tempaddressDetailArray objectAtIndex:0]];
        [textfield setTag:100];
    }else if(indexPath.row==1){
        [titlelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"country"] uppercaseString]]];
        [textfield setPlaceholder:[delegate.languageDict valueForKey:@"select_country"]];
        [textfield setEnabled:NO];
        [textfield setText:[tempaddressDetailArray objectAtIndex:1]];
        [textfield setTag:101];
    }else if(indexPath.row==2){
        [titlelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"pickuppoinoperator"] uppercaseString]]];
        [textfield setPlaceholder:[delegate.languageDict objectForKey:@"Enter your PicupPoint Operator"]];
        [textfield setText:[tempaddressDetailArray objectAtIndex:2]];
        [textfield setTag:102];
    }else if(indexPath.row==3){
        [titlelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"pickuppoint"] uppercaseString]]];
        [textfield setPlaceholder:[delegate.languageDict objectForKey:@"Enter your Pickup Point"]];
        [textfield setText:[tempaddressDetailArray objectAtIndex:3]];
        [textfield setTag:103];
    }else if(indexPath.row==4){
        [titlelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"mobileno"] uppercaseString]]];
        [textfield setPlaceholder:[delegate.languageDict objectForKey:@"Enter your phone number"]];
        [textfield setText:[tempaddressDetailArray objectAtIndex:4]];
        //[textfield setTag:104];
        
        [textfield setText:[tempaddressDetailArray objectAtIndex:4]];
        [textfield setKeyboardType:UIKeyboardTypeNumberPad];
        textfield.inputAccessoryView = toolBarnumber;
        [textfield setTag:104];
    }
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [textfield setTextAlignment:NSTextAlignmentRight];
        [titlelbl setTextAlignment:NSTextAlignmentRight];
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==1){
       // if([buyNowtype isEqualToString:@"NO"]){
            [self.view endEditing:YES];
//            [pickerview setFrame:CGRectMake(0,delegate.windowHeight-210,delegate.windowWidth, 210)];
            [myPickerView setFrame:CGRectMake(0, 44, delegate.windowWidth, 150)];
            [PickerBGView setHidden:NO];

       // }
    }
}



#pragma  mark - ParsingFunction

-(void)gettrackdetails:(NSString *)api_username api_password:(NSString *)api_password order_id:(NSString *)order_id
{
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@gettrackdetails",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&order_id=%@",restAuth,order_id];
        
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
                else
                {
                    
                    
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                 message:[delegate.languageDict objectForKey:@"Something went wrong, try after sometime"]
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
        [dataTask resume];
}

-(void)orderstatus:(NSString *)api_username api_password:(NSString *)api_password orderid:(NSString *)order_id chstatus:(NSString *)chstatus subject:(NSString *)subject message:(NSString *)message id:(NSString *)id shippingdate:(NSString *)shippingdate couriername:(NSString *)couriername courierservice:(NSString *)courierservice trackid:(NSString *)trackid notes:(NSString *)notes {
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@orderstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&orderid=%@&chstatus=%@&subject=%@&message=%@&id=%@&shippingdate=%@&couriername=%@&courierservice=%@&trackid=%@&notes=%@",restAuth,order_id,chstatus,subject,message,id,shippingdate,couriername,courierservice,trackid,notes];
        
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

-(void)loadaddressValues:(NSMutableArray*)addressArray type:(NSString*)addresstype buynow:(NSString*)buynowtype
{
    @try {
        addressDetailArray = [[NSMutableArray alloc] init];
        if(![addresstype isEqualToString:@"new"]){
            [addressDetailArray addObject:addressArray];
            NSLog(@"addressDetailArray:%@",addressDetailArray);
            NSLog(@"addressDetailArray:%@",[addressDetailArray objectAtIndex:0]);

        }
    } @catch (NSException *exception)
    {
        [addressDetailArray addObject:addressArray];
    }
    @finally
    {
        buyNowtype = buynowtype;
        type = addresstype;

        NSLog(@"addressDetailArray:%@",addressDetailArray);
    }
    
}


-(void)addShipping:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id full_name:(NSString *)full_name country_id:(NSString *)country_id country_name:(NSString *)country_name phone_no:(NSString *)phone_no pickup_point_operator:(NSString *)pickup_point_operator pickup_point:(NSString *)pickup_point shipping_id :(NSString *)shipping_id defaultpickup : (NSString *)defaultpickup
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@addpickuppointdetails",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&full_name=%@&country_id=%@&country_name=%@&phone_no=%@&pickup_point_operator=%@&pickup_point=%@&shipping_id=%@&default=%@",restAuth,user_id,full_name,country_id,country_name,phone_no,pickup_point_operator,pickup_point,shipping_id,defaultpickup];
        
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
                NSLog(@"PRINT RESPONSE %@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    NSString * message=@"";
                    if([type isEqualToString:@"new"]){
                        message=[delegate.languageDict objectForKey:@"Address_added_successfully"];
                        if (_isFirst) {
                            [self setDefaultAddress:[responseDictionary valueForKeyPath:@"result.shippingaddressId"]];
                        }
                    }else{
                        message=[delegate.languageDict objectForKey:@"Address_updated_successfully"];
                    }if([buyNowtype isEqualToString:@"YES"]){
                        [[delegate.buynowArray objectAtIndex:0] setObject:@"" forKey:@"address"];
                        [[delegate.buynowArray objectAtIndex:0] setObject:[responseDictionary objectForKey:@"result"] forKey:@"address"];
                    }
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        
             
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                     message:message
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            
                                                        if([buyNowtype isEqualToString:@"YES"]){
//                                                            CheckoutPage * checkoutPageObj = [[CheckoutPage alloc]initWithNibName:@"CheckoutPage" bundle:nil];
//                                                            checkoutPageObj.backcheckout = @"back";
//                                                            [self.navigationController pushViewController:checkoutPageObj animated:YES];
//                                                            [checkoutPageObj release];
                                                            [self.navigationController popViewControllerAnimated:YES];

                                                           
                                                        }else{
                                                            [self.navigationController popViewControllerAnimated:YES];
                                                      }
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                 
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:@"Alert!"
                                                     message:[responseDictionary objectForKey:@"result"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                                        if([buyNowtype isEqualToString:@"YES"]){
                                                            CheckoutPage * checkoutPageObj = [[CheckoutPage alloc]initWithNibName:@"CheckoutPage" bundle:nil];
                                                            checkoutPageObj.backcheckout = @"back";
                                                            
                                                            [self.navigationController pushViewController:checkoutPageObj animated:YES];
                                                            [checkoutPageObj release];
                                                        }else{
                                                            [self.navigationController popViewControllerAnimated:YES];
                                                        }
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
               
                        [self stopLoading];
                    });
                }
            }
        }];
        [dataTask resume];
    
}

-(void)setDefaultAddress:(NSString *)shippingid{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@setdefaultshipping",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&shipping_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],shippingid];
    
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
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
#pragma mark load productbeforeAdd

-(void) defaultDataParsing
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@productbeforeadd",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
        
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

                    
                    [delegate.addcategoryFilterDict removeAllObjects];
                    [delegate.addcategoryFilterDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                    NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                    [countryListArray addObjectsFromArray:[delegate.addcategoryFilterDict objectForKey:@"country"]];
                    for (int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"country"]count]; i++)
                    {
                        if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                        {
                            [countryListArray removeObjectAtIndex:i];
                            [delegate.addcategoryFilterDict setObject:countryListArray forKey:@"country"];
                            break;
                        }
                    }
                    if([buyNowtype isEqualToString:@"YES"])
                    {
                        NSLog(@"%@",delegate.buynowArray);
//                        for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"country"] count];i++){
//                            if([[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:i]objectForKey:@"country_id"] intValue]==[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"country_id"]intValue])
//                            {
//                                [tempaddressDetailArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%@-%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:i]objectForKey:@"country_id"],[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:i]objectForKey:@"country_name"]]];
//                                [tempaddressDetailArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:i]objectForKey:@"country_name"]]];
//                            }
//                        }
                    }
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                    [trackTableview reloadData];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                    });
                }
            }
        }];
        [dataTask resume];
}

- (IBAction)savebtnTapped:(id)sender
{
    [self.view endEditing:YES];
    NSLog(@"tempaddressDetailArray:%@",tempaddressDetailArray);
   
    
    NSString * message = @"";
    if(![self.title isEqualToString:@"Pickup Point"])
    {
    if([[tempaddressDetailArray objectAtIndex:0] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter nick name"];
    }
    else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:0]].length<1){
        message = [delegate.languageDict objectForKey:@"please enter nick name atleast 4 characters"];
    }
    else if([[tempaddressDetailArray objectAtIndex:1] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please select countrye"];
    }
    else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:1]].length<1){
        message = [delegate.languageDict objectForKey:@"please enter name atleast 4 characters"];
    }
    else if([[tempaddressDetailArray objectAtIndex:2] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please Enter your PicupPoint Operatorer"];
    }else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:2]].length<1){
        message = [delegate.languageDict objectForKey:@"please enter address 1 atleast 4 characters"];
    }else if([[tempaddressDetailArray objectAtIndex:3] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter Pickup Point"];
    }else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:3]].length<1){
        message = [delegate.languageDict objectForKey:@"please enter city atleast 3 characters"];
    }else if([[tempaddressDetailArray objectAtIndex:4] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter phone number"];
    }else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:4]].length<1){
        message = [delegate.languageDict objectForKey:@"please enter state atleast 3 characters"];
    }
    }
    else{
        if([[tempaddressDetailArray objectAtIndex:0] isEqualToString:@""]){
            message = [delegate.languageDict objectForKey:@"please enter nick name"];
        }
//        else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:0]].length<1){
//            message = [delegate.languageDict objectForKey:@"please enter nick name atleast 4 characters"];
//        }
        else if([[tempaddressDetailArray objectAtIndex:1] isEqualToString:@""]){
            message = [delegate.languageDict objectForKey:@"please select country"];
        }
//        else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:1]].length<1){
//            message = [delegate.languageDict objectForKey:@"please enter name atleast 4 characters"];
//        }
        else if([[tempaddressDetailArray objectAtIndex:2] isEqualToString:@""]){
            message = [delegate.languageDict objectForKey:@"please Enter your PicupPoint Operatorer"];
        }
//        else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:2]].length<1){
//            message = [delegate.languageDict objectForKey:@"please enter address 1 atleast 4 characters"];
//        }
        else if([[tempaddressDetailArray objectAtIndex:3] isEqualToString:@""]){
            message = [delegate.languageDict objectForKey:@"please enter Pickup Point"];
        }
//        else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:3]].length<1){
//            message = [delegate.languageDict objectForKey:@"please enter city atleast 3 characters"];
//        }
        else if([[tempaddressDetailArray objectAtIndex:4] isEqualToString:@""]){
            message = [delegate.languageDict objectForKey:@"please enter phone number"];
        }else if([NSString stringWithFormat:@"%@",[tempaddressDetailArray objectAtIndex:4]].length<1){
            message = [delegate.languageDict objectForKey:@"please enter state atleast 3 characters"];
        }
    }
    if([message isEqualToString:@""]){
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];

        if([type isEqualToString:@"new"]){
//                [self addShipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] full_name:[tempaddressDetailArray objectAtIndex:0] nick_name:@"" country_id:[tempaddressDetailArray objectAtIndex:9] country_name:[tempaddressDetailArray objectAtIndex:1] state:@"" address1:@"" address2:@"" city:@"" zip_code:@"" phone_no:[tempaddressDetailArray objectAtIndex:4] defaultaddress:@"0" shipping_id:@"0" pickup_point_operator:[tempaddressDetailArray objectAtIndex:2] pickup_point:[tempaddressDetailArray objectAtIndex:3]];
            
            [self addShipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] full_name:[tempaddressDetailArray objectAtIndex:0] country_id:[tempaddressDetailArray objectAtIndex:5] country_name:[tempaddressDetailArray objectAtIndex:1] phone_no:[tempaddressDetailArray objectAtIndex:4] pickup_point_operator:[tempaddressDetailArray objectAtIndex:2] pickup_point:[tempaddressDetailArray objectAtIndex:3] shipping_id:@"0" defaultpickup:@"0"];
        }
        else{
           // [self addShipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] full_name:[tempaddressDetailArray objectAtIndex:0] nick_name:@"" country_id:[tempaddressDetailArray objectAtIndex:9] country_name:[tempaddressDetailArray objectAtIndex:1] state:@" " address1:@"" address2:@"" city:@"" zip_code:@"" phone_no:[tempaddressDetailArray objectAtIndex:4] defaultaddress:@"" shipping_id:@"" pickup_point_operator:[tempaddressDetailArray objectAtIndex:2] pickup_point:[tempaddressDetailArray objectAtIndex:3]];
            
            
            [self addShipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] full_name:[tempaddressDetailArray objectAtIndex:0] country_id:[tempaddressDetailArray objectAtIndex:5] country_name:[tempaddressDetailArray objectAtIndex:1] phone_no:[tempaddressDetailArray objectAtIndex:4] pickup_point_operator:[tempaddressDetailArray objectAtIndex:2] pickup_point:[tempaddressDetailArray objectAtIndex:3] shipping_id:[tempaddressDetailArray objectAtIndex:6] defaultpickup:[tempaddressDetailArray objectAtIndex:7]];
        }
    }else{
        if([self.title isEqualToString:@"Pickup Point"])
        {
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
        }
        else{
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
        }
    }
}




#pragma mark - PickerView Initalization

-(void) pickerSetting
{
    pickerSelectedIndex=0;
    
    PickerBGView =[[UIView alloc]init];
    [PickerBGView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-50)];
    [PickerBGView setBackgroundColor:clearcolor];
    [self.view addSubview:PickerBGView];
    
    UIButton * hidePickerBtn = [[[UIButton alloc] init] autorelease];
    [hidePickerBtn setBackgroundImage:[UIImage imageNamed:@"transparentBtn.png"] forState:UIControlStateNormal];
    [hidePickerBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, PickerBGView.frame.size.height-200)];
    [hidePickerBtn addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [PickerBGView addSubview:hidePickerBtn];
    
    pickerview=[[UIView alloc]init];
    [pickerview setFrame:CGRectMake(0,PickerBGView.frame.size.height-250,delegate.windowWidth, 270)];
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
    
    
    toolBar=[[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,self.view.bounds.size.width, 44)]autorelease];
//    [toolBar sizeToFit];
    toolBar.translucent=NO;
    toolBar.barTintColor=AppThemeColor;
    [toolBar setFrame:CGRectMake(0, 0, delegate.windowWidth, 44)];

    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[NSString stringWithFormat:@"%@\t",[delegate.languageDict objectForKey:@"Done"]] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    [toolBar setItems:[NSArray arrayWithObjects:spacer,doneButton, nil]animated:NO];
    [cancelButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                          [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                          whitecolor, NSForegroundColorAttributeName,
                                          nil] forState:UIControlStateNormal];
    [doneButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                        [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                        whitecolor, NSForegroundColorAttributeName,
                                        nil] forState:UIControlStateNormal];
    [pickerview addSubview:toolBar];
    [PickerBGView setHidden:YES];
}

#pragma mark  Picker View Data source
-(NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView{
    return 1;
}

-(NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component{
    return [[delegate.addcategoryFilterDict objectForKey:@"country"]count];
}

#pragma mark  Picker View Delegate

-(void)pickerView:(UIPickerView *)pickerView didSelectRow: (NSInteger)row inComponent:(NSInteger)component{
    pickerSelectedIndex = (int)row;
}

- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(UIView *)view{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, pickerView.frame.size.width, 44)];
    label.backgroundColor = [UIColor whiteColor];
    label.textColor = headercolor;
    [label setTextAlignment:NSTextAlignmentCenter];
    label.font = [UIFont fontWithName:appFontRegular size:18];
    label.text = [NSString stringWithFormat:@" %@", [[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:row]objectForKey:@"country_name"]];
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

#pragma mark - TextFieldDelegate

- (void) animateTextField: (UITextField*) textField up: (BOOL) up
{
    const int movementDistance = 80; // tweak as needed
    const float movementDuration = 0.3f; // tweak as needed
    int movement = (up ? -movementDistance : movementDistance);
    [UIView beginAnimations: @"anim" context: nil];
    [UIView setAnimationBeginsFromCurrentState: YES];
    [UIView setAnimationDuration: movementDuration];
    self.view.frame = CGRectOffset(self.view.frame, 0, movement);
    [UIView commitAnimations];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    actifText = textField;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}

-(void)textFieldDidEndEditing:(UITextField *)textField
{
    [textField resignFirstResponder];
    actifText = nil;
    if(textField.tag==100){
        [tempaddressDetailArray replaceObjectAtIndex:0 withObject:textField.text];
    }else if(textField.tag==101){
        [tempaddressDetailArray replaceObjectAtIndex:1 withObject:textField.text];
    }else if(textField.tag==102){
        [tempaddressDetailArray replaceObjectAtIndex:2 withObject:textField.text];
    }else if(textField.tag==103){
        [tempaddressDetailArray replaceObjectAtIndex:3 withObject:textField.text];
    }else if(textField.tag==104){
        [tempaddressDetailArray replaceObjectAtIndex:4 withObject:textField.text];
    }
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range
                                                                   withString:string];
//
//    if([textField.text length]<500){
//        if([textField.text length]>0){
//            if(textField.tag==100){
//                if([string isEqualToString:@" "]){
//                    return NO;
//                }
//            }
//            NSString *lastChar = [textField.text substringFromIndex:[textField.text length] - 1];
//            if([lastChar isEqualToString:@" "]){
//                if([string isEqualToString:lastChar]){
//                    return NO;
//                }
//            }
//        }
//
//        if(textField.tag==100){
//            return resultText.length <= 18;
//        }else if(textField.tag==101){
//            return resultText.length <= 30;
//        }else if(textField.tag==102 || textField.tag==103){
//            return resultText.length <= 60;
//        }else if(textField.tag==104 || textField.tag==105){
//            return resultText.length <= 40;
//        }
//        else{
//            return YES;
//        }
//    }
    
    
    if([textField.text length]<500){
        if([textField.text length]>0){
            NSString *lastChar = [textField.text substringFromIndex:[textField.text length] - 1];
            if([lastChar isEqualToString:@" "]){
                if([string isEqualToString:lastChar]){
                    return NO;
                }
            }
        }
                if(textField.tag==100){
                    return resultText.length <= 18;
                }else if(textField.tag==101){
                    return resultText.length <= 30;
                }else if(textField.tag==102 || textField.tag==103){
                    return resultText.length <= 60;
                }else if(textField.tag==104 || textField.tag==105){
                    return resultText.length <= 40;
                }else if(textField.tag==107){
                    return resultText.length <= 20;
                }else if(textField.tag==108){
                    return resultText.length <= 19;
                }
                else{
                    return YES;
                }

        const char * _char = [string cStringUsingEncoding:NSUTF8StringEncoding];
        int isBackSpace = strcmp(_char, "\b");
        if( ![string isEqualToString:[string stringByTrimmingCharactersInSet:[NSCharacterSet newlineCharacterSet]]] ) {
            [textField resignFirstResponder];
            return NO;
        }
        else  if (isBackSpace == -8)
        {
            return YES;
        }
    }
    
    else{
        return NO;
    }
    return YES;

    
}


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
    
    // Apply new size of table view
    trackTableview.frame = frame;
    
    // Scroll the table view to see the TextField just above the keyboard
    if (actifText)
    {
        CGRect textFieldRect = [trackTableview convertRect:actifText.bounds fromView:actifText];
        [trackTableview scrollRectToVisible:textFieldRect animated:NO];
    }
    
    [UIView commitAnimations];
}


-(void) keyboardWillHide:(NSNotification *)note
{
    CGRect keyboardBounds;
    [[note.userInfo valueForKey:UIKeyboardFrameBeginUserInfoKey] getValue: &keyboardBounds];
    
    // Detect orientation
    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
    CGRect frame = trackTableview.frame;
    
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
    
    // Apply new size of table view
    trackTableview.frame = frame;
    
    [UIView commitAnimations];
}

-(void) keyboardWillShow:(NSNotification *)note{
    NSDictionary *userInfo = [note userInfo];
    NSValue *keyboardBoundsValue = [userInfo objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGFloat keyboardHeight = [keyboardBoundsValue CGRectValue].size.height;
    UIEdgeInsets insets = [trackTableview contentInset];
    [trackTableview setContentInset:UIEdgeInsetsMake(insets.top, insets.left, keyboardHeight, insets.right)];
    [UIView commitAnimations];
}

-(void) keyboardWillHide:(NSNotification *)note{
    UIEdgeInsets insets = [trackTableview contentInset];
    [trackTableview setContentInset:UIEdgeInsetsMake(insets.top, insets.left, 0., insets.right)];
    [UIView commitAnimations];
}
 */


-(void)done
{
    
    NSLog(@"pickerSelectedIndex:%d",pickerSelectedIndex);
    NSLog(@"addcategoryFilterDict country:%@",[delegate.addcategoryFilterDict objectForKey:@"country"]);
    NSLog(@"pickerSelectedIndex:%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]);

    [tempaddressDetailArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]]];
    [tempaddressDetailArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@-%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_id"],[[[delegate.addcategoryFilterDict objectForKey:@"country"]objectAtIndex:pickerSelectedIndex]objectForKey:@"country_name"]]];

    [PickerBGView setHidden:YES];
    [trackTableview reloadData];
}
-(void)donenumberpad
{
    [self.view endEditing:YES];
}



#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [trackTableview release];
    [footerView release];
    [saveBtn release];
    [super dealloc];
}
@end

