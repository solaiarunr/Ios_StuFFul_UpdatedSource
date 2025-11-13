//
//  shippingDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 20/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "shippingDetail.h"
#import "EditTrackDetail.h"

@interface shippingDetail ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end

@implementation shippingDetail


- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    trackDetailArray = [[NSMutableArray alloc] init];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [footerView setHidden:YES];
    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        trackBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);
    }
    //Properties
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [MainView setBackgroundColor:BackGroundColor];
    [trackTableview reloadData];
    [trackTableview setBackgroundColor:BackGroundColor];
    trackBtn.titleLabel.font = [UIFont fontWithName:appFontBold size:delegate.titleSize];
    [trackBtn setTitle:[delegate.languageDict objectForKey:@"edittracking"] forState:UIControlStateNormal];
    [trackBtn setBackgroundColor:AppThemeColor];

    [backBtn setEnabled:YES];
    status = @"";
    
    //Function call
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self gettrackdetails:apiusername api_password:apipassword order_id:orderid];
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

    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [backBtn setEnabled:YES];
    [footerView setHidden:YES];
            [trackTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, MainView.frame.size.height)];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    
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
    if([type isEqualToString:@"myorder"]){
            [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[delegate.myorderParticularArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]]];
    }else{
        [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[delegate.mysaleParticularArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]]];
    }
    [orderImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [orderImg setContentMode:UIViewContentModeScaleAspectFill];
    orderImg.layer.masksToBounds=YES;
    orderImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:orderImg];
    
    UILabel * itemnamelbl = [[[UILabel alloc]init]autorelease];
    [itemnamelbl setText:[delegate.languageDict objectForKey:@"shippingdetails"]];
    [itemnamelbl setTextColor:[UIColor whiteColor]];
    [itemnamelbl setBackgroundColor:clearcolor];
    [itemnamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemnamelbl setFrame:CGRectMake(100+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [itemnamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:itemnamelbl];
    

    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [orderImg setFrame:CGRectMake(delegate.windowWidth-50+[HSUtility adjustablePadding], 0, 40, 40)];
        [itemnamelbl setTextAlignment:NSTextAlignmentRight];
        [itemnamelbl setFrame:CGRectMake(55+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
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
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-150)/2, 30, 30)];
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
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==1){
    CGSize couriernamelblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[trackDetailArray objectAtIndex:0] objectForKey:@"couriername"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        return couriernamelblSuggestedSize.height+36;
    }else if(indexPath.row==2){
        CGSize servicelblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[trackDetailArray objectAtIndex:0] objectForKey:@"courierservice"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        return servicelblSuggestedSize.height+36;
    }else if(indexPath.row==3){
        CGSize tracklblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[trackDetailArray objectAtIndex:0] objectForKey:@"trackingid"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        return tracklblSuggestedSize.height+36;
    }
    else if(indexPath.row==4){
        CGSize notesLabelSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[trackDetailArray objectAtIndex:0] objectForKey:@"notes"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        return notesLabelSuggestedSize.height+36;
    }
    return 56;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if([trackDetailArray count]!=0){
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
        [shippingdatelbl setText:[NSString stringWithFormat:@"%@ :",[[delegate.languageDict objectForKey:@"shippingdetails"] uppercaseString]]];
        [shippingdatelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [shippingdatelbl setTextColor:filterHeadercolor];
        [shippingdatelbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:shippingdatelbl];
        
        double unixTimeStamp1 = [[[trackDetailArray objectAtIndex:0] objectForKey:@"shippingdate"] doubleValue];
        NSTimeInterval _interval=unixTimeStamp1;
        NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
        NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
        [_formatter setLocale:[NSLocale currentLocale]];
        [_formatter setDateFormat:@"MMM dd yyyy"];
        NSString *_date=[_formatter stringFromDate:date1];
        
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
        [courierlbl setText:[NSString stringWithFormat:@"%@ :",[[delegate.languageDict objectForKey:@"couriername"] uppercaseString]]];
        [courierlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [courierlbl setTextColor:filterHeadercolor];
        [courierlbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:courierlbl];
        
        UILabel * couriernamelbl = [[[UILabel alloc] init] autorelease];
        [couriernamelbl setText:[[trackDetailArray objectAtIndex:0] objectForKey:@"couriername"]];
        [couriernamelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [couriernamelbl setTextColor:headercolor];
        couriernamelbl.lineBreakMode = NSLineBreakByWordWrapping;
        couriernamelbl.numberOfLines = 0;
        [contentView addSubview:couriernamelbl];
        
        CGSize couriernamelblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:couriernamelbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        [couriernamelbl setFrame:CGRectMake(20, 30, delegate.windowWidth-40 , couriernamelblSuggestedSize.height)];

        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, couriernamelbl.frame.origin.y+couriernamelbl.frame.size.height+5)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [courierlbl setTextAlignment:NSTextAlignmentRight];
            [couriernamelbl setTextAlignment:NSTextAlignmentRight];
        }
    }else if(indexPath.row==2){
        UILabel * courierservicelbl = [[[UILabel alloc] init] autorelease];
        [courierservicelbl setText:[NSString stringWithFormat:@"%@ :",[[delegate.languageDict objectForKey:@"shippingservice"] uppercaseString]]];
        [courierservicelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [courierservicelbl setTextColor:filterHeadercolor];
        [courierservicelbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:courierservicelbl];
        
        UILabel * servicelbl = [[[UILabel alloc] init] autorelease];
        [servicelbl setText:[[trackDetailArray objectAtIndex:0] objectForKey:@"courierservice"]];
        [servicelbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [servicelbl setTextColor:headercolor];
        servicelbl.lineBreakMode = NSLineBreakByWordWrapping;
        servicelbl.numberOfLines = 0;
        [contentView addSubview:servicelbl];
        
        CGSize servicelblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:servicelbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        [servicelbl setFrame:CGRectMake(20, 30, delegate.windowWidth-40 , servicelblSuggestedSize.height)];
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, servicelbl.frame.origin.y+servicelbl.frame.size.height+5)];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [servicelbl setTextAlignment:NSTextAlignmentRight];
            [courierservicelbl setTextAlignment:NSTextAlignmentRight];
        }
    }else if(indexPath.row==3){
        UILabel * trackinglbl = [[[UILabel alloc] init] autorelease];
        [trackinglbl setText:[NSString stringWithFormat:@"%@ :",[[delegate.languageDict objectForKey:@"trackingid"] uppercaseString]]];
        [trackinglbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [trackinglbl setTextColor:filterHeadercolor];
        [trackinglbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:trackinglbl];
        
        UILabel * tracklbl = [[[UILabel alloc] init] autorelease];
        [tracklbl setText:[[trackDetailArray objectAtIndex:0] objectForKey:@"trackingid"]];
        [tracklbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        tracklbl.lineBreakMode = NSLineBreakByWordWrapping;
        tracklbl.numberOfLines = 0;
        [tracklbl setTextColor:headercolor];
        [contentView addSubview:tracklbl];
        
        CGSize tracklblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:tracklbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        [tracklbl setFrame:CGRectMake(20, 30, delegate.windowWidth-40 , tracklblSuggestedSize.height)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [trackinglbl setTextAlignment:NSTextAlignmentRight];
            [tracklbl setTextAlignment:NSTextAlignmentRight];
        }
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, tracklbl.frame.origin.y+tracklbl.frame.size.height+5)];
        
    }else{
        UILabel * noteslbl = [[[UILabel alloc] init] autorelease];
        [noteslbl setText:[NSString stringWithFormat:@"%@ :",[[delegate.languageDict objectForKey:@"notes"] uppercaseString]]];
        [noteslbl setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [noteslbl setTextColor:filterHeadercolor];
        [noteslbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:noteslbl];
        
        UILabel * notesLabel = [[[UILabel alloc] init] autorelease];
        [notesLabel setText:[[trackDetailArray objectAtIndex:0] objectForKey:@"notes"]];
        [notesLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        notesLabel.lineBreakMode = NSLineBreakByWordWrapping;
        notesLabel.numberOfLines = 0;
        [notesLabel setTextColor:headercolor];
        [contentView addSubview:notesLabel];
        
        CGSize notesLabelSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:notesLabel.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-40 lableHeight:FLT_MAX];
        [notesLabel setFrame:CGRectMake(20, 30, delegate.windowWidth-40 , notesLabelSuggestedSize.height)];
        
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
                        [trackDetailArray removeAllObjects];
                            [trackDetailArray addObject:[responseDictionary objectForKey:@"result"]];
                        [trackTableview reloadData];
                        [backBtn setEnabled:YES];
                        [self stopLoading];
                    });

                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [backBtn setEnabled:YES];
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:@"Something went wrong, try after sometime"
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
              
                    });
                }
            }
        }];
        [dataTask resume];
}

-(void)orderstatus:(NSString *)api_username api_password:(NSString *)api_password orderid:(NSString *)order_id chstatus:(NSString *)chstatus subject:(NSString *)subject message:(NSString *)message id:(NSString *)id shippingdate:(NSString *)shippingdate couriername:(NSString *)couriername courierservice:(NSString *)courierservice trackid:(NSString *)trackid notes:(NSString *)notes
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@orderstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&order_id=%@&chstatus=%@&subject=%@&message=%@&id=%@&shippingdate=%@&couriername=%@&courierservice=%@&trackid=%@&notes=%@",restAuth,order_id,chstatus,subject,message,id,shippingdate,couriername,courierservice,trackid,notes];
        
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
                            if([[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
                                [[trackDetailArray objectAtIndex:0] setObject:@"cancelled" forKey:@"status"];
                            }else if([[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"] || [[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
                                if(    [status isEqualToString: @"cancel"]){
                                    [[trackDetailArray objectAtIndex:0] setObject:@"cancelled" forKey:@"status"];
                                }
                                
                                
                            }else if([[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]  || [[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
                                
                            }else if([[[trackDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                                [[trackDetailArray objectAtIndex:0] setObject:@"delivered" forKey:@"status"];
                            }
                        [trackTableview reloadData];
                        
                });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                [backBtn setEnabled:YES];
            }
        }];
        [dataTask resume];
}

-(void)loadtrackValues:(NSString*)order_id type:(NSString*)trackType{
    orderid = order_id;
    type = trackType;
}

- (IBAction)addEditTracking:(id)sender {
    EditTrackDetail * pageObj = [[EditTrackDetail alloc]initWithNibName:@"EditTrackDetail" bundle:nil];
    [pageObj loadtrackValues:orderid type:@"mysale"];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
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
