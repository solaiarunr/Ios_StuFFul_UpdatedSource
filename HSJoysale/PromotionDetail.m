//
//  PromotionDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Login user show promotion product information here,
 * This page will call when user click his own promoted product click promote detail
 * Then Profile page> my promotion> urgent,ad,expire tab click any promotion this page will call.
 */

#import "PromotionDetail.h"
#import "createPromotion.h"

@interface PromotionDetail ()

@end

@implementation PromotionDetail

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [footerView setHidden:YES];
    
    //Properties
    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [footerView addSubview:viewlabel];
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [promoteDetailTableview reloadData];
    [promoteDetailTableview setBackgroundColor:BackGroundColor];
    [backBtn setEnabled:YES];
//    [repromoteBtn.titleLabel setFont:ButtonFont];
//    [repromoteBtn.layer setCornerRadius:3];
//    [repromoteBtn.layer setMasksToBounds:YES];
//    [repromoteBtn setTitle:[delegate.languageDict objectForKey:@"repromote_your_list"] forState:UIControlStateNormal];
//    [repromoteBtn setBackgroundColor:AppThemeColor];
    
    //Fuction call
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self barButtonFunction];
    //    [self checkRepromoteCondition];
    [super viewDidLoad];
}
- (void)viewDidAppear:(BOOL)animated {
    
    NSLog(@"viewDidAppear home");

    [super viewDidAppear:animated];
    
    
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    //Appearance
    [self setNeedsStatusBarAppearanceUpdate];

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    
    if([productDetail count]>0){
        [promoteDetailTableview setHidden:NO];
        [self checkRepromoteCondition];
        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

    }else{
        [promoteDetailTableview setHidden:YES];
    }
    [backBtn setEnabled:YES];
    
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
    
    UIImageView * userImg = [[[UIImageView alloc] init] autorelease];
    [userImg setBackgroundColor:clearcolor];
    [userImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [userImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [userImg setContentMode:UIViewContentModeScaleAspectFill];
    userImg.layer.masksToBounds=YES;
    userImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:userImg];
    
    UILabel * usernamelbl = [[[UILabel alloc]init]autorelease];
    [usernamelbl setText:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]];
    [usernamelbl setTextColor:BlackTextColor];
    [usernamelbl setBackgroundColor:clearcolor];
    [usernamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [usernamelbl setFrame:CGRectMake(100+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [usernamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:usernamelbl];
    
   /* if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [usernamelbl setTextAlignment:NSTextAlignmentRight];
        [userImg setFrame:CGRectMake(delegate.windowWidth-50+[HSUtility adjustablePadding], 0, 40, 40)];
        [usernamelbl setFrame:CGRectMake(55,5,delegate.windowWidth-110,34)];
    }*/
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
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
    [promoteDetailTableview setHidden:YES];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [promoteDetailTableview setHidden:NO];
}
#pragma mark TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 460;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
    
    UIImageView * Itemimage = [[[UIImageView alloc]init]autorelease];
    [Itemimage setContentMode:UIViewContentModeScaleAspectFill];
    Itemimage.layer.masksToBounds=YES;
    [Itemimage setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
    [Itemimage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/%@/%@",appimageURL,[[productDetail objectAtIndex:0] objectForKey:@"item_id"],[[productDetail objectAtIndex:0] objectForKey:@"item_image"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [contentView addSubview:Itemimage];
    
    UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
    [itemLabel setText:[[productDetail objectAtIndex:0] objectForKey:@"item_name"]];
    [itemLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemLabel setTextColor:headercolor];
    [itemLabel setFrame:CGRectMake(20, 200, delegate.windowWidth-40, 50)];
    [contentView addSubview:itemLabel];
    
    UILabel * PromotionTypeLbl = [[[UILabel alloc] init] autorelease];
    [PromotionTypeLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Promotion_type"]]];
    [PromotionTypeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [PromotionTypeLbl setTextColor:filterHeadercolor];
    [PromotionTypeLbl setFrame:CGRectMake(20, 250, 125, 20)];
    [contentView addSubview:PromotionTypeLbl];
    
    UILabel * typeLabel = [[[UILabel alloc] init] autorelease];
    [typeLabel setText:[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"]];
    [typeLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [typeLabel setTextColor:NameColor];
    [typeLabel setFrame:CGRectMake(20, 270, 125, 20)];
    [contentView addSubview:typeLabel];
    if([[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"] isEqualToString:@"urgent"]){
        [typeLabel setText:[delegate.languageDict objectForKey:@"urgent"]];

    }
    else if([[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"] isEqualToString:@"adds"]){
        [typeLabel setText:[delegate.languageDict objectForKey:@"adds"]];
    }
    UIView *lineview = [[[UIView alloc] init] autorelease];
    [lineview setBackgroundColor:lineviewColor];
    [lineview setFrame:CGRectMake(150, 250, 1, 40)];
    [contentView addSubview:lineview];
    
    UILabel * AmountLabel = [[[UILabel alloc] init] autorelease];
    [AmountLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Paid_amount"]]];
    [AmountLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [AmountLabel setTextColor:filterHeadercolor];
    [AmountLabel setFrame:CGRectMake(175, 250, 150, 20)];
    [contentView addSubview:AmountLabel];
    
    UILabel * paidAmtlbl = [[[UILabel alloc] init] autorelease];
    [paidAmtlbl setText:[NSString stringWithFormat:@"%@ %@",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],[[productDetail objectAtIndex:0] objectForKey:@"paid_amount"]]];
    [paidAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [paidAmtlbl setTextColor:headercolor];
    [paidAmtlbl setFrame:CGRectMake(175, 270, 150, 20)];
    [contentView addSubview:paidAmtlbl];
    
    
    UILabel * TransactionLbl = [[[UILabel alloc] init] autorelease];
    [TransactionLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Transaction_id"]]];
    [TransactionLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [TransactionLbl setTextColor:filterHeadercolor];
    [TransactionLbl setFrame:CGRectMake(20, 300, delegate.windowWidth-40, 20)];
    [contentView addSubview:TransactionLbl];
    
    UILabel * TransactionIDLbl = [[[UILabel alloc] init] autorelease];
    [TransactionIDLbl setText:[[productDetail objectAtIndex:0] objectForKey:@"transaction_id"]];
    [TransactionIDLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [TransactionIDLbl setTextColor:headercolor];
    [TransactionIDLbl setFrame:CGRectMake(20, 320, delegate.windowWidth-40, 20)];
    [contentView addSubview:TransactionIDLbl];
    
    UILabel * ValidLabel = [[[UILabel alloc] init] autorelease];
    [ValidLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"up_to"]]];
    [ValidLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [ValidLabel setTextColor:filterHeadercolor];
    
    UILabel * DateLabel = [[[UILabel alloc] init] autorelease];
    NSArray * datesplit = [[[productDetail objectAtIndex:0] objectForKey:@"upto"] componentsSeparatedByString:@" - "];
    NSString * dateconvert= [NSString stringWithFormat:@"%@ - %@",[self Changemonth:[datesplit objectAtIndex:0]],[self Changemonth:[datesplit objectAtIndex:1]]];

    [DateLabel setText:dateconvert];
    [DateLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [DateLabel setTextColor:headercolor];
    
    
    UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
    [statusLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Status"]]];
    [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [statusLbl setTextColor:filterHeadercolor];
    [statusLbl setFrame:CGRectMake(20, 350, delegate.windowWidth-40, 20)];
    [contentView addSubview:statusLbl];
    
    
    UILabel * StatusText = [[[UILabel alloc] init] autorelease];
    [StatusText setText:[[productDetail objectAtIndex:0] objectForKey:@"status"]];
    [StatusText setFont:[UIFont fontWithName:appFontRegular size:18]];
    [StatusText setTextColor:StatusBlueTextColor];
    [StatusText setFrame:CGRectMake(20, 370, delegate.windowWidth-40, 20)];
    [contentView addSubview:StatusText];
    if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Live"]){
        [StatusText setText:[delegate.languageDict objectForKey:@"Live"]];
    }else if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Expired"]){
        [StatusText setText:[delegate.languageDict objectForKey:@"expired"]];
    }else{
        
    }
    if(![[type uppercaseString] isEqualToString:@"URGENT"]){
        [ValidLabel setFrame:CGRectMake(20, 350, delegate.windowWidth-40, 20)];
        [contentView addSubview:ValidLabel];
        
        [DateLabel setFrame:CGRectMake(20, 370, delegate.windowWidth-40, 20)];
        [contentView addSubview:DateLabel];
        [statusLbl setFrame:CGRectMake(20, 400, delegate.windowWidth-40, 20)];
        [StatusText setFrame:CGRectMake(20, 420, delegate.windowWidth-40, 20)];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
        
    }else{
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 410)];
    }
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [itemLabel setTextAlignment:NSTextAlignmentRight];
        [PromotionTypeLbl setTextAlignment:NSTextAlignmentRight];
        [typeLabel setTextAlignment:NSTextAlignmentRight];
        [AmountLabel setTextAlignment:NSTextAlignmentRight];
        [paidAmtlbl setTextAlignment:NSTextAlignmentRight];
        [TransactionLbl setTextAlignment:NSTextAlignmentRight];
        [TransactionIDLbl setTextAlignment:NSTextAlignmentRight];
        [statusLbl setTextAlignment:NSTextAlignmentRight];
        [StatusText setTextAlignment:NSTextAlignmentRight];
        [ValidLabel setTextAlignment:NSTextAlignmentRight];
        [DateLabel setTextAlignment:NSTextAlignmentRight];
        
        [PromotionTypeLbl setFrame:CGRectMake(delegate.windowWidth-145, 250, 125, 20)];
        [typeLabel setFrame:CGRectMake(delegate.windowWidth-145, 270, 125, 20)];
        [lineview setFrame:CGRectMake(delegate.windowWidth-145, 250, 1, 40)];
        [AmountLabel setFrame:CGRectMake(20, 250, delegate.windowWidth-185, 20)];
        [paidAmtlbl setFrame:CGRectMake(20, 270, delegate.windowWidth-185, 20)];
        
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma  mark - Repromote product

- (IBAction)repromoteBtnTapped:(id)sender {
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:[[productDetail objectAtIndex:0] objectForKey:@"id"]];
    [productDetailArray addObject:[[productDetail objectAtIndex:0] objectForKey:@"item_name"]];
    [productDetailArray addObject:[NSString stringWithFormat:@"%@/%@/%@",appimageURL,[[productDetail objectAtIndex:0] objectForKey:@"item_id"],[[productDetail objectAtIndex:0] objectForKey:@"item_image"]]];
    createPromotion * pageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [pageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

-(void)loadPromoteDetailValues:(NSMutableArray*)promoteDetailArray :(NSString*)pro_type
{
    [footerView setHidden:YES];
    type=pro_type;
    productDetail = [[NSMutableArray alloc] init];
    [productDetail addObject:promoteDetailArray];
    
    [self checkRepromoteCondition];
}

#pragma  mark - ParsingFunction

-(void)loadPromoteValues:(NSString*)itemid
{
    [footerView setHidden:YES];
    [backBtn setEnabled:NO];

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Checkpromotion",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@",restAuth,itemid];
        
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
                        productDetail = [[NSMutableArray alloc] init];
                        [productDetail addObject:[responseDictionary objectForKey:@"result"]];
                        type=[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"];
                        [promoteDetailTableview reloadData];
                        [self barButtonFunction];
                        [self checkRepromoteCondition];
                        [backBtn setEnabled:YES];
                        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}



#pragma mark - show/hide repromote button
-(void) checkRepromoteCondition{
    if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Live"]){
        [footerView setHidden:YES];
    }else{
        [footerView setHidden:NO];
    }
}
-(NSString *)Changemonth : (NSString*)Timestamp{
    NSString * replacemnth =@"";
    
    NSDateFormatter *dateFormatter=[[NSDateFormatter alloc]init];;
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    NSTimeInterval epoch = [Timestamp doubleValue];
    NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
    NSString * date_locale=[dateFormatter stringFromDate:date];
    replacemnth=[date_locale stringByReplacingOccurrencesOfString:[date_locale substringToIndex:3] withString:[delegate.languageDict objectForKey:[date_locale substringToIndex:3]]];
    
    return replacemnth;
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [promoteDetailTableview release];
    [footerView release];
    [repromoteBtn release];
    [super dealloc];
}
@end
