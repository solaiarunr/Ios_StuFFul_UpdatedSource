//
//  EditTrackDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 21/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "EditTrackDetail.h"

@interface EditTrackDetail ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end

@implementation EditTrackDetail

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    trackDetailArray = [[NSMutableArray alloc] init];
    temptrackDetailArray = [[NSMutableArray alloc] init];
    
    // Register notification when the keyboard will be hide
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
    
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [footerView setHidden:YES];
    //Properties
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [MainView setBackgroundColor:BackGroundColor];
    [trackTableview reloadData];
    [trackTableview setBackgroundColor:BackGroundColor];
    trackBtn.titleLabel.font = [UIFont fontWithName:appFontBold size:delegate.titleSize];
    [trackBtn setTitle:[delegate.languageDict objectForKey:@"markasshipped"] forState:UIControlStateNormal];
    [backBtn setEnabled:YES];
    [trackBtn setBackgroundColor:AppThemeColor];

    _formatter=[[NSDateFormatter alloc]init];
//    [_formatter setLocale:[NSLocale currentLocale]];
    [_formatter setDateFormat:@"MMM dd yyyy"];
    
    
    NSTimeInterval ti = [[NSDate date] timeIntervalSince1970];
    time_t unix_Time =  (time_t)ti;

    status = @"";
    [temptrackDetailArray addObject:[NSString stringWithFormat:@"%ld",unix_Time]];//shippingdate
    [temptrackDetailArray addObject:@"**********"];//couriername
    [temptrackDetailArray addObject:@"**********"];//courierservice
    [temptrackDetailArray addObject:@"**********"];//trackingid
    [temptrackDetailArray addObject:@"**********"];//notes
    [temptrackDetailArray addObject:@"0"];//id

    //Function call
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self gettrackdetails:apiusername api_password:apipassword order_id:orderid];
    [self pickerSetting];
    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        trackBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);
        [MainView addSubview:footerView];
    }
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
        //Appearance
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        [self.navigationController setNavigationBarHidden:NO];
        [backBtn setEnabled:YES];
        [footerView setHidden:NO];
        NSLog(@"delegate.myorderParticularArray before:%@",delegate.mysaleParticularArray);
        
        NSLog(@"delegate.myorderParticularArray:%@",delegate.mysaleParticularArray);
        //    if([type isEqualToString:@"myorder"]){
        //        [footerView setHidden:YES];
        //        [trackTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, MainView.frame.size.height)];
        //    }
    } @catch (NSException *exception) {
        
    } @finally {
        
    }
    
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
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
    
    UIImageView * orderImg = [[[UIImageView alloc] init] autorelease];
    [orderImg setBackgroundColor:clearcolor];
    [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[delegate.mysaleParticularArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]]];
    [orderImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [orderImg setContentMode:UIViewContentModeScaleAspectFill];
    orderImg.layer.masksToBounds=YES;
    orderImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:orderImg];
    
    UILabel * itemnamelbl = [[[UILabel alloc]init]autorelease];
    [itemnamelbl setText:[delegate.languageDict objectForKey:@"shippingdetails"]];
    [itemnamelbl setTextColor:[UIColor blackColor]];
    [itemnamelbl setBackgroundColor:clearcolor];
    [itemnamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemnamelbl setFrame:CGRectMake(100+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [itemnamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:itemnamelbl];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [orderImg setFrame:CGRectMake(delegate.windowWidth-50+[HSUtility adjustablePadding], 0, 40, 40)];
        [itemnamelbl setTextAlignment:NSTextAlignmentRight];
        [itemnamelbl setFrame:CGRectMake(55,5,delegate.windowWidth-110,34)];
    }
    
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
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        return 56;
    }else{
        return 86;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if([temptrackDetailArray count]!=0){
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
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 55)];
    
    if(indexPath.row==0){
        UILabel * shippingdatelbl = [[[UILabel alloc] init] autorelease];
        [shippingdatelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"shippingdetails"] uppercaseString]]];
        [shippingdatelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [shippingdatelbl setTextColor:filterHeadercolor];
        [shippingdatelbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:shippingdatelbl];
        
        double unixTimeStamp1 = [[temptrackDetailArray objectAtIndex:0] doubleValue];
        NSTimeInterval _interval=unixTimeStamp1;
        NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
        NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
        
        UILabel * shippingdtlbl = [[[UILabel alloc] init] autorelease];
        [shippingdtlbl setText:[_date uppercaseString]];
        [shippingdtlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippingdtlbl setTextColor:headercolor];
        [shippingdtlbl setFrame:CGRectMake(20, 30, delegate.windowWidth-40, 20)];
        [contentView addSubview:shippingdtlbl];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [shippingdtlbl setTextAlignment:NSTextAlignmentRight];
            [shippingdatelbl setTextAlignment:NSTextAlignmentRight];
        }

    }else if(indexPath.row==1){
        UILabel * courierlbl = [[[UILabel alloc] init] autorelease];
        [courierlbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"couriername"] uppercaseString]]];
        [courierlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [courierlbl setTextColor:filterHeadercolor];
        [courierlbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:courierlbl];
        
        UITextView * couriernamelbl = [[[UITextView alloc] init] autorelease];
        [couriernamelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [couriernamelbl setTextColor:headercolor];
        [contentView addSubview:couriernamelbl];
        [couriernamelbl setTag:101];
        [couriernamelbl setFrame:CGRectMake(15, 30, delegate.windowWidth-40 , 50)];
        [couriernamelbl setDelegate:self];

        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, couriernamelbl.frame.origin.y+couriernamelbl.frame.size.height+5)];
        [couriernamelbl setText:[temptrackDetailArray objectAtIndex:1]];

        if([[temptrackDetailArray objectAtIndex:1] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:1] isEqualToString:@""]){
            [couriernamelbl setTextColor:Placeholdercolor];
        }
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [courierlbl setTextAlignment:NSTextAlignmentRight];
            [couriernamelbl setTextAlignment:NSTextAlignmentRight];
        }

        
    }else if(indexPath.row==2){
        UILabel * courierservicelbl = [[[UILabel alloc] init] autorelease];
        [courierservicelbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"shippingservice"] uppercaseString]]];
        [courierservicelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [courierservicelbl setTextColor:filterHeadercolor];
        [courierservicelbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:courierservicelbl];
        
        UITextView * servicelbl = [[[UITextView alloc] init] autorelease];
        [servicelbl setText:[temptrackDetailArray objectAtIndex:2]];
        [servicelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [servicelbl setTextColor:headercolor];
        [contentView addSubview:servicelbl];
        [servicelbl setTag:102];
        [servicelbl setFrame:CGRectMake(15, 30, delegate.windowWidth-40 , 50)];
        [servicelbl setDelegate:self];
        if([[temptrackDetailArray objectAtIndex:2] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:2] isEqualToString:@""]){
            [servicelbl setTextColor:Placeholdercolor];
        }
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, servicelbl.frame.origin.y+servicelbl.frame.size.height+5)];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [servicelbl setTextAlignment:NSTextAlignmentRight];
            [courierservicelbl setTextAlignment:NSTextAlignmentRight];
        }
    }else if(indexPath.row==3){
        UILabel * trackinglbl = [[[UILabel alloc] init] autorelease];
        [trackinglbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"trackingid"] uppercaseString]]];
        [trackinglbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [trackinglbl setTextColor:filterHeadercolor];
        [trackinglbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:trackinglbl];
        
        UITextView * tracklbl = [[[UITextView alloc] init] autorelease];
        [tracklbl setText:[temptrackDetailArray objectAtIndex:3]];
        [tracklbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [tracklbl setTextColor:headercolor];
        [contentView addSubview:tracklbl];
        [tracklbl setTag:103];
        [tracklbl setDelegate:self];

        [tracklbl setFrame:CGRectMake(15, 30, delegate.windowWidth-40 , 50)];
        if([[temptrackDetailArray objectAtIndex:3] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:3] isEqualToString:@""]){
            [tracklbl setTextColor:Placeholdercolor];
        }
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, tracklbl.frame.origin.y+tracklbl.frame.size.height+5)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [trackinglbl setTextAlignment:NSTextAlignmentRight];
            [tracklbl setTextAlignment:NSTextAlignmentRight];
        }
    }else{
        UILabel * noteslbl = [[[UILabel alloc] init] autorelease];
        [noteslbl setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"notes"] uppercaseString]]];
        [noteslbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [noteslbl setTextColor:filterHeadercolor];
        [noteslbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:noteslbl];
        
        UITextView * notesLabel = [[[UITextView alloc] init] autorelease];
        [notesLabel setText:[temptrackDetailArray objectAtIndex:4]];
        [notesLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [notesLabel setTextColor:headercolor];
        [contentView addSubview:notesLabel];
        [notesLabel setTag:104];
        [notesLabel setFrame:CGRectMake(15, 30, delegate.windowWidth-40 , 50)];
        [notesLabel setDelegate:self];
        if([[temptrackDetailArray objectAtIndex:4] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:4] isEqualToString:@""]){
            [notesLabel setTextColor:Placeholdercolor];
        }
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, notesLabel.frame.origin.y+notesLabel.frame.size.height+5)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [noteslbl setTextAlignment:NSTextAlignmentRight];
            [notesLabel setTextAlignment:NSTextAlignmentRight];
        }
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        [self.view endEditing:YES];
        pickerSelectedIndex=0;
        [pickerview setFrame:CGRectMake(0,delegate.windowHeight-304,delegate.windowWidth, 260)];
        [myPickerView setFrame:CGRectMake(0, 44, delegate.windowWidth, 216)];
        [PickerBGView setHidden:NO];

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
                    [trackDetailArray addObject:[responseDictionary objectForKey:@"result"]];
                    NSLog(@"trackDetailArray:%@",trackDetailArray);
                    NSLog(@"trackDetailArray:%@",[[trackDetailArray objectAtIndex:0] objectForKey:@"couriername"]);
                    [temptrackDetailArray replaceObjectAtIndex:0 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"shippingdate"]];
                    [temptrackDetailArray replaceObjectAtIndex:1 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"couriername"]];
                    [temptrackDetailArray replaceObjectAtIndex:2 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"courierservice"]];
                    [temptrackDetailArray replaceObjectAtIndex:3 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"trackingid"]];
                    [temptrackDetailArray replaceObjectAtIndex:4 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"notes"]];
                    [temptrackDetailArray replaceObjectAtIndex:5 withObject:[[trackDetailArray objectAtIndex:0] objectForKey:@"id"]];
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [trackTableview reloadData];
                    [backBtn setEnabled:YES];
                        [self stopLoading];
                        [self.view setUserInteractionEnabled:YES];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {

                    dispatch_async(dispatch_get_main_queue(), ^{
                        [backBtn setEnabled:YES];
                        [self stopLoading];
                        [self.view setUserInteractionEnabled:YES];

                    });
                }
            }
        }];
        [dataTask resume];
}

-(void)orderstatus:(NSString *)api_username api_password:(NSString *)api_password orderid:(NSString *)order_id chstatus:(NSString *)chstatus subject:(NSString *)subject message:(NSString *)message id:(NSString *)id shippingdate:(NSString *)shippingdate couriername:(NSString *)couriername courierservice:(NSString *)courierservice trackid:(NSString *)trackid notes:(NSString *)notes {
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    NSLog(@"api_username :%@ api_password :%@ orderid :%@ chstatus :%@ subject :%@ message :%@ id :%@ shippingdate :%@ couriername :%@ courierservice :%@ trackid :%@ notes:%@ ",api_username ,api_password ,orderid ,chstatus ,subject ,message ,id ,shippingdate ,couriername ,courierservice ,trackid ,notes);
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@orderstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&orderid=%@&chstatus=%@&subject=%@&message=%@&id=%@&shippingdate=%@&couriername=%@&courierservice=%@&trackid=%@&notes=%@",restAuth,orderid,chstatus,subject,message,[temptrackDetailArray objectAtIndex:5],shippingdate,couriername,courierservice,trackid,notes];
        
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
                    [[delegate.mysaleParticularArray objectAtIndex:0] setObject:@"shipped" forKey:@"status"];
                    NSMutableDictionary *trackDic = [[NSMutableDictionary alloc] initWithCapacity:0];
                
                    NSMutableDictionary *tracktempDic = [[NSMutableDictionary alloc] initWithCapacity:0];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:0] forKey:@"shippingdate"];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:1] forKey:@"couriername"];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:2] forKey:@"courierservice"];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:3] forKey:@"trackingid"];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:4] forKey:@"notes"];
                    [tracktempDic setObject:[temptrackDetailArray objectAtIndex:5] forKey:@"id"];
                    NSMutableArray * trackarray = [[NSMutableArray alloc] initWithCapacity:0];
                    [trackarray addObject:tracktempDic];
                    NSLog(@"trackarray:%@:",trackarray);
                    [trackDic setObject:[trackarray objectAtIndex:0] forKey:@"trackingdetails"];
                    
                    //            }
                    [[delegate.mysaleParticularArray objectAtIndex:0] setObject:[trackDic objectForKey:@"trackingdetails"] forKey:@"trackingdetails"];
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                     message:[delegate.languageDict objectForKey:@"tracking_details_updated"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        
                        
                        
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                                        [self.navigationController popViewControllerAnimated:YES];
                                                    }];
              
                        
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                 
                    [trackTableview reloadData];
                        [self stopLoading];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:@"Failure"
                                                     message:[responseDictionary objectForKey:@"result"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        
                        
                        
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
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

-(void)loadtrackValues:(NSString*)order_id type:(NSString*)trackType
{
    orderid = order_id;
    type = trackType;
}

- (IBAction)addEditTracking:(id)sender
{
    [self.view endEditing:YES];
    NSLog(@"unixTime:%ld",unixTime);
    NSLog(@"temptrackDetailArray:%@",temptrackDetailArray);

    NSString * message = @"";
    if([[temptrackDetailArray objectAtIndex:1] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:1] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter courier name"];
    }else if([NSString stringWithFormat:@"%@",[temptrackDetailArray objectAtIndex:1]].length<4){
        message = [delegate.languageDict objectForKey:@"please enter courier name atleast 4 characters"];
    }else if([[temptrackDetailArray objectAtIndex:2] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:2] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter courier service"];
    }else if([NSString stringWithFormat:@"%@",[temptrackDetailArray objectAtIndex:2]].length<4){
        message = [delegate.languageDict objectForKey:@"please enter courier service atleast 4 characters"];
    }else if([[temptrackDetailArray objectAtIndex:3] isEqualToString:@"**********"] || [[temptrackDetailArray objectAtIndex:3] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"please enter TrackingID"];
    }else if([NSString stringWithFormat:@"%@",[temptrackDetailArray objectAtIndex:3]].length<4){
        message = [delegate.languageDict objectForKey:@"please enter TrackingID atleast 4 characters"];
    }
    if([message isEqualToString:@""])
    {
        [self orderstatus:apiusername api_password:apipassword orderid:orderid chstatus:@"Track" subject:@"" message:@"" id:[temptrackDetailArray objectAtIndex:5] shippingdate:[temptrackDetailArray objectAtIndex:0] couriername:[temptrackDetailArray objectAtIndex:1] courierservice:[temptrackDetailArray objectAtIndex:2] trackid:[temptrackDetailArray objectAtIndex:3] notes:[temptrackDetailArray objectAtIndex:4]];
    }else{
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:@"Alert!"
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



#pragma mark - PickerView Initalization

-(void) pickerSetting
{
    pickerSelectedIndex=0;
    
    PickerBGView =[[UIView alloc]init];
    [PickerBGView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-65)];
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
    
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    NSDate *currentDate = [NSDate date];
    NSDateComponents *comps = [[NSDateComponents alloc] init];
    [comps setYear:10];
    NSDate *maxDate = [calendar dateByAddingComponents:comps toDate:currentDate options:0];
    
    CGRect pickerFrame=CGRectMake(0, 44, delegate.windowWidth, 206);
    myPickerView=[[UIDatePicker alloc]initWithFrame:pickerFrame];
    [myPickerView setBackgroundColor:clearcolor];
    [myPickerView setDate:[NSDate date]];
    myPickerView.datePickerMode = UIDatePickerModeDate;
    [myPickerView setMaximumDate:maxDate];
    [myPickerView setMinimumDate:[NSDate date]];
    [myPickerView setValue:headercolor forKey:@"textColor"];
    [pickerview addSubview:myPickerView];

    
    UIToolbar *toolBar=[[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,self.view.bounds.size.width, 44)]autorelease];
    [toolBar sizeToFit];
    toolBar.translucent=NO;
    toolBar.barTintColor=AppThemeColor;
    
    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    [toolBar setItems:[NSArray arrayWithObjects:cancelButton,spacer,doneButton, nil]animated:NO];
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



-(void)cancel
{
    [PickerBGView setHidden:YES];
}

#pragma mark - TextView Delegate

- (BOOL) textViewShouldBeginEditing:(UITextView *)textView
{
    actifText = textView;
    NSLog(@"textView:%ld",(long)textView.tag);
    if([textView.text isEqualToString:@"**********"]){
        textView.text = @"";
        [textView setTextColor:headercolor];
    }
    return YES;
}


-(void)textViewDidEndEditing:(UITextView *)textView
{
    actifText = nil;
    [textView resignFirstResponder];
    if(textView.text.length == 0){
        [textView setText:@"**********"];
        [textView setTextColor:Placeholdercolor];
    }
    if (textView.tag==101)
    {
        [temptrackDetailArray replaceObjectAtIndex:1 withObject:textView.text];
    }else if (textView.tag==102)
    {
        [temptrackDetailArray replaceObjectAtIndex:2 withObject:textView.text];
    }else if (textView.tag==103)
    {
        [temptrackDetailArray replaceObjectAtIndex:3 withObject:textView.text];
    }else if (textView.tag==104)
    {
        [temptrackDetailArray replaceObjectAtIndex:4 withObject:textView.text];
    }
    
}

-(void) textViewDidChange:(UITextView *)textView
{
    if(textView.text.length == 0){
        textView.textColor = Placeholdercolor;
        [textView setText:@"**********"];
        [textView setTextColor:Placeholdercolor];
        [textView resignFirstResponder];
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    if([textView.text length]<500){
        if([textView.text length]>0){
            NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
            if([lastChar isEqualToString:@" "]){
                if([text isEqualToString:lastChar]){
                    return NO;
                }
            }
        }
        NSString *resultText = [textView.text stringByReplacingCharactersInRange:range
                                                                      withString:text];
        if([text isEqualToString:@"\n"]) {
            [textView resignFirstResponder];
            if(textView.text.length == 0){
                textView.textColor = Placeholdercolor;
                [textView setText:@"**********"];
            }
        }
        return resultText.length <= 250;
    }else{
        return NO;
    }
    return YES;
}
-(void) keyboardWillShow:(NSNotification *)note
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


-(void)done
{
    
    NSTimeInterval ti = [myPickerView.date timeIntervalSince1970];
    
    unixTime = (time_t)ti;
    NSLog(@"unixTime in done:%ld",unixTime);

    NSLog(@"date in done:%@",myPickerView.date);
    NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
    NSDate *eventDate = myPickerView.date;
    [dateFormat setDateFormat:@"MMM dd yyyy"];
    
    NSString *dateString = [dateFormat stringFromDate:eventDate];
    NSLog(@"date in done:%@",[dateString uppercaseString]);
    [temptrackDetailArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%ld",unixTime]];
    [PickerBGView setHidden:YES];
    [trackTableview reloadData];
}



-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}
#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [trackTableview release];
    [footerView release];
    [super dealloc];
}
@end
