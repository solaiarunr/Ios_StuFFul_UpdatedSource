//
//  AdPromotion.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 28/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * If Login user, Promoted his product and Advertise means we show this in this page
 * My promotion> Advertisement tab
 * we show transaction related information.
 */

#import "AdPromotion.h"
#import "PromotionDetail.h"
@interface AdPromotion ()

@end

@implementation AdPromotion


- (void)viewDidLoad {
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    adPromotionArray = [[NSMutableArray alloc] init];

    //Appearance
    
    [self.navigationController setNavigationBarHidden:NO];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

;
    
    //Properties
    if (is_iPhoneX) {
        [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-160)];
    }else{
        [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-120)];
    }
    [adTableview setBackgroundColor:BackGroundColor];
    [adTableview reloadData];
    
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 53, 320, 515);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    
    UIImageView *loadingErrorImageView = [[[UIImageView alloc]init] autorelease];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 200);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    [adTableview addSubview:loadingErrorViewBG];
    [loadingErrorViewBG setHidden:YES];

    //FunctionCall
    [self noItemFindFunction];
    [self loadingIndicator];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self loadingsimalarPageData:@"ad"];
    }
    [super viewDidLoad];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[[UIView alloc] init] autorelease];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [adTableview addSubview:loadingErrorViewBG];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, (loadingErrorViewBG.frame.size.height/2-200), 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [adTableview addSubview:loadingErrorViewBG];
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
    [loadingErrorViewBG setHidden:YES];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([adPromotionArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}

#pragma mark - CallingApiModal

-(void) apiCallingFunction:(NSString *)api_username api_password:(NSString*)api_password type:(NSString *)type user_id:(NSString *)user_id
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@mypromotions",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&type=%@",restAuth,user_id,type];
        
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
                        [adPromotionArray removeAllObjects];
                        [adPromotionArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
                        [adTableview reloadData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [self checkIfhavsData];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    [self checkIfhavsData];
                    });
                }
            }
        }];
        [dataTask resume];
}

#pragma mark - Data Parsing

-(void) loadingsimalarPageData:(NSString *)type
{
    [self apiCallingFunction:apiusername api_password:apipassword type:type  user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] ];
}




#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 95;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [adPromotionArray count];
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    {
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:whitecolor];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[[adPromotionArray objectAtIndex:indexPath.row] objectForKey:@"item_name"]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(20, 10, delegate.windowWidth-90, 30)];
        [contentView addSubview:itemLabel];
        
        UILabel * ValidLabel = [[[UILabel alloc] init] autorelease];
        [ValidLabel setText:[delegate.languageDict objectForKey:@"validupto"]];
        [ValidLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [ValidLabel setTextColor:filterHeadercolor];
        [ValidLabel setFrame:CGRectMake(20, 40, delegate.windowWidth-40, 20)];
        [contentView addSubview:ValidLabel];
        
        UILabel * DateLabel = [[[UILabel alloc] init] autorelease];
        NSArray * datesplit = [[[adPromotionArray objectAtIndex:indexPath.row] objectForKey:@"upto"] componentsSeparatedByString:@" - "];
        NSString * dateconvert= [NSString stringWithFormat:@"%@ - %@",[self Changemonth:[datesplit objectAtIndex:0]],[self Changemonth:[datesplit objectAtIndex:1]]];
        [DateLabel setText:dateconvert];

        [DateLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [DateLabel setTextColor:AppThemeColor];
        [DateLabel setFrame:CGRectMake(20, 60, delegate.windowWidth-40, 20)];
        [contentView addSubview:DateLabel];
        
        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(delegate.windowWidth-55, 35, 20, 20)];
        [contentView addSubview:arrowImg];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [itemLabel setTextAlignment:NSTextAlignmentRight];
            [ValidLabel setTextAlignment:NSTextAlignmentRight];
            [DateLabel setTextAlignment:NSTextAlignmentRight];
            [itemLabel setFrame:CGRectMake(50, 10, delegate.windowWidth-60, 30)];
            [ValidLabel setFrame:CGRectMake(50, 40, delegate.windowWidth-60, 20)];
            [DateLabel setFrame:CGRectMake(50, 60, delegate.windowWidth-60, 20)];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            [arrowImg setFrame:CGRectMake(5, 35, 20, 20)];
        }

        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
    }
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self PromotionDetailTapped:[adPromotionArray objectAtIndex:indexPath.row]];
}

#pragma  mark - Redirect to Promote Detail page

-(void) PromotionDetailTapped:(NSMutableArray*)promoteDetailArray
{
    PromotionDetail * PromotionDetailObj = [[PromotionDetail alloc]initWithNibName:@"PromotionDetail" bundle:nil];
    //-(void)loadPromoteDetailValues:(NSMutableArray*)promoteDetailArray;
    [PromotionDetailObj loadPromoteDetailValues:promoteDetailArray:@"Ad"];
    [self.navigationController pushViewController:PromotionDetailObj animated:YES];
    [PromotionDetailObj release];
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
@end
