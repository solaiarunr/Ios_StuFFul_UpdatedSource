//
//  ExpPromotion.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 28/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * If Login user, Promoted his product and expire means we show this in this page
 * My promotion> expire tab
 * Use can Repromote his product again
 */

#import "ExpPromotion.h"
#import "PromotionDetail.h"

@interface ExpPromotion ()

@end

@implementation ExpPromotion


- (void)viewDidLoad {
    
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    
    //Properties
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 53, 320, 515);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 200);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    [expTableview addSubview:loadingErrorViewBG];
    [loadingErrorViewBG setHidden:YES];
    
    
    
    //Properties
    if (is_iPhoneX) {
        [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-160)];
    }else{
        [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-120)];
    }
    [expTableview setBackgroundColor:BackGroundColor];
    [expTableview reloadData];
    
    //Functionality
    expPromotionArray = [[NSMutableArray alloc] init];
    
    //FunctionCall
    [self noItemFindFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else{
        [self loadingsimalarPageData:@"expire"];
    }
    [super viewDidLoad];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[UIView alloc] init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [expTableview addSubview:loadingErrorViewBG];
    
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
    [expTableview addSubview:loadingErrorViewBG];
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
    if ([expPromotionArray count] == 0)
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
                        [expPromotionArray removeAllObjects];
                        [expPromotionArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
                        [expTableview reloadData];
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
    return 46;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [expPromotionArray count];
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
    {
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:whitecolor];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 40)];
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[[expPromotionArray objectAtIndex:indexPath.row] objectForKey:@"item_name"]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 30)];
        [contentView addSubview:itemLabel];
        
        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(delegate.windowWidth-40, 10, 20, 20)];
        [contentView addSubview:arrowImg];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [itemLabel setTextAlignment:NSTextAlignmentRight];
            [itemLabel setFrame:CGRectMake(50, 5, delegate.windowWidth-60, 30)];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            [arrowImg setFrame:CGRectMake(5, 10, 20, 20)];
        }
        
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
        
    }
    return cell;
}



#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self PromotionDetailTapped:[expPromotionArray objectAtIndex:indexPath.row]];
}

#pragma  mark - Redirect to Promote Detail page

-(void) PromotionDetailTapped:(NSMutableArray*)promoteDetailArray
{
    PromotionDetail * PromotionDetailObj = [[PromotionDetail alloc]initWithNibName:@"PromotionDetail" bundle:nil];
    [PromotionDetailObj loadPromoteDetailValues:promoteDetailArray:@"Expire"];
    [self.navigationController pushViewController:PromotionDetailObj animated:YES];
    [PromotionDetailObj release];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
