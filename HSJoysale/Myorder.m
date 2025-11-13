//
//  Myorder.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "Myorder.h"
#import "MyOrderDetail.h"
#import "NSDate+DateMath.h"

@interface Myorder ()

@end

@implementation Myorder

- (void)viewDidLoad {
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    myorderArray = [[NSMutableArray alloc] init];
    dateFormatter=[[NSDateFormatter alloc]init];
    refreshControl = [[UIRefreshControl alloc]init];

    //Appearance
    [self.view setBackgroundColor:BackGroundClearColor];
    [self.navigationController setNavigationBarHidden:NO];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    

    //Properties
    [mainView setBackgroundColor:BackGroundClearColor];
    [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-120)];
    [myorderTableview setBackgroundColor:BackGroundColor];
    [myorderTableview reloadData];
    
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [myorderTableview addSubview:refreshControl];
    myorderTableview.alwaysBounceVertical = YES;
    if (is_iPhoneX) {
        [myorderTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-160)];
    }else{
        [myorderTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-115)];
    }
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 53, 320, 515);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    
    UIImageView *loadingErrorImageView = [[[UIImageView alloc]init] autorelease];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 200);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    [myorderTableview addSubview:loadingErrorViewBG];
    [loadingErrorViewBG setHidden:YES];
    
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];

    
    //FunctionCall
    [self noItemFindFunction];
    [self loadingIndicator];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myorders:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:@"0" limit:@"20"];
    }

    [super viewDidLoad];
    
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[[UIView alloc] init] autorelease];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [myorderTableview addSubview:loadingErrorViewBG];
    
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noorderfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [myorderTableview addSubview:loadingErrorViewBG];
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void)viewWillAppear:(BOOL)animated{
    [self viewAppearance];
    [myorderTableview reloadData];
    [self setNeedsStatusBarAppearanceUpdate];

    if(![delegate.myorderIndexpath isEqualToString:@""] && [myorderArray count]!=0){
        NSLog(@"myorderArray:%@",[myorderArray objectAtIndex:[delegate.myorderIndexpath intValue]]);
        NSLog(@"myorderParticularArray:%@",delegate.myorderParticularArray);
    
        
        [myorderArray replaceObjectAtIndex:[delegate.myorderIndexpath intValue] withObject:[delegate.myorderParticularArray objectAtIndex:0]];
        delegate.myorderIndexpath=@"";
        [delegate.myorderParticularArray replaceObjectAtIndex:0 withObject:@""];
        [myorderTableview reloadData];
    }
    
    [super viewWillAppear:YES];
}

#pragma mark - appearance

- (void) viewAppearance
{
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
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
    [refreshControl endRefreshing];
    [myorderTableview finishInfiniteScroll];

}

#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([myorderArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}



#pragma mark - send Request Proxy
#pragma mark  CallingApiModal

-(void)myorders :(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id offset:(NSString *)offset limit:(NSString *)limit {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@myorders",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=%@&limit=%@",restAuth,user_id,offset,limit];
        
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
                    NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
                    [dict addEntriesFromDictionary:responseDictionary];

                    dispatch_async(dispatch_get_main_queue(), ^{
                        if ([[[responseDictionary objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                        {
                            [dict addEntriesFromDictionary: [delegate.defensiveClassObj myorderParsing:dict]];
                        }
                        if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
                            [myorderArray addObjectsFromArray:[dict objectForKey:@"result"]];
                        }
                        if([myorderArray count]%20 == 0 && [myorderArray count]>=20)
                        {
                            [myorderTableview addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                [self bottomrefreshTable:^{
                                }];
                            }];
                        }
                        [myorderTableview reloadData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [self checkIfhavsData];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

#pragma mark  pulltoRefresh and loadmore ParsingFunction

- (void)refreshTable
{
    [myorderArray removeAllObjects];
    [myorderTableview reloadData];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        [self myorders:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:@"0" limit:@"20"];
    }
}

- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([myorderArray count]%20 == 0 && [myorderArray count]>=20)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            NSLog(@"MYORDERS %lu",(unsigned long)[myorderArray count]);
            [self myorders:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:[NSString stringWithFormat:@"%lu",(unsigned long)[myorderArray count]] limit:@"20"];
        }
    }
    if(completion) {
        completion();
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }
    
}

#pragma mark - WSDL DelegateMethod

//proxy finished, (id)data is the object of the relevant method service
-(void)proxyRecievedError:(NSException*)ex InMethod:(NSString*)method{
    NSLog(@"Exeption in service %@",method);
    
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [self checkIfhavsData];
}
//proxy finished, (id)data is the object of the relevant method service
-(void)proxydidFinishLoadingData:(id)data InMethod:(NSString*)method
{
    NSLog(@"Service %@ Done!",method);
    NSLog(@"Data: %@",data);
    
    NSMutableDictionary * dict = [[[NSMutableDictionary alloc]init] autorelease];
    [dict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:[data dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil]];
    if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
    {
        dict = [delegate.defensiveClassObj myorderParsing:dict];
    }else if([[dict objectForKey:@"status"]isEqualToString:@"error"]){
        [HSUtility adminDisable];
    }
    if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
        [myorderArray addObjectsFromArray:[dict objectForKey:@"result"]];
    }
    if([myorderArray count]%20 == 0 && [myorderArray count]>=20)
    {
        [myorderTableview addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
            [self bottomrefreshTable:^{
            }];
        }];
    }
    [myorderTableview reloadData];
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [self checkIfhavsData];
}


#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 125;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [myorderArray count];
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
    @try
    {
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:whitecolor];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 120)];
        
        UIImageView *order_img = [[[UIImageView alloc] init] autorelease];
        [order_img sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]]];
        [order_img setContentMode:UIViewContentModeScaleAspectFit];
        [order_img setFrame:CGRectMake(0, 0, 120, 120)];
        [contentView addSubview:order_img];
        
        double unixTimeStamp1 = [[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"saledate"] doubleValue];
        NSTimeInterval _interval=unixTimeStamp1;
        NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
        NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
        [_formatter setLocale:[NSLocale currentLocale]];
        [_formatter setDateFormat:@"MMM dd yyyy"];
        NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
        NSString * statusStr=@"";
   
        
        statusStr = [NSString stringWithFormat:@"%@ %@",_date,[delegate.languageDict valueForKey:@"ORDER ON"]];
        UILabel * DateLabel = [[[UILabel alloc] init] autorelease];
        [DateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [DateLabel setTextColor:SecondaryTextColor];
        [DateLabel setFrame:CGRectMake(130, 10, delegate.windowWidth-140, 15)];
        [DateLabel setText:[statusStr uppercaseString]];
        [contentView addSubview:DateLabel];
        
        CGRect textRect = [[delegate attributestringtostring:[[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"itemname"]] boundingRectWithSize: CGSizeMake(delegate.windowWidth-140, 10000000) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:delegate.titleSize]} context:nil];
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[delegate attributestringtostring:[[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"itemname"]]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
        [itemLabel setTextColor:AppTextColor];
        [itemLabel setFrame:CGRectMake(130, 25, delegate.windowWidth-140, 15)];
        [itemLabel setNumberOfLines:2];
        if(textRect.size.height>20){
            [itemLabel setFrame:CGRectMake(130, 25, delegate.windowWidth-140, 30)];
        }
        UILabel * statusLabel = [[[UILabel alloc] init] autorelease];
        [statusLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [statusLabel setTextColor:whitecolor];
        [statusLabel setTextAlignment:NSTextAlignmentCenter];
        [contentView addSubview:statusLabel];
        NSString * statusstr = @"";
        
        
        TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
        ratingView.contentMode = UIViewContentModeScaleAspectFill;
        ratingView.maxRating = 5;
        ratingView.minRating = 0;
        ratingView.rating = [[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"rating"]floatValue];
        ratingView.editable = NO;
        ratingView.halfRatings = YES;
        ratingView.floatRatings = YES;
        [contentView addSubview:ratingView];
        
        
        UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
        [ratingCount setText:[NSString stringWithFormat:@"(%@)",[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"rating"]]];
        [ratingCount setFont:[UIFont fontWithName:appFontRegular size:15]];
        [ratingCount setTextAlignment:NSTextAlignmentLeft];
        [ratingCount setNumberOfLines:1];
        [ratingCount setTextColor:headercolor];
        [ratingCount setBackgroundColor:clearcolor];
        [contentView addSubview:ratingCount];
        
        [ratingView setHidden:YES];
        [ratingCount setHidden:YES];
        
        //  need to check buynow flag

        
        
        if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            statusstr = [delegate.languageDict objectForKey:@"Order Canceled"];
            [statusLabel setBackgroundColor:redcolor];
        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"pending"]){
            statusstr = [delegate.languageDict objectForKey:@"Pending"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"processing"]){
            statusstr = [delegate.languageDict objectForKey:@"Under Processing"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"paid"] || [[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"delivered"]){
            statusstr = [delegate.languageDict objectForKey:@"Item delivered"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusstr = [delegate.languageDict objectForKey:@"Claimed"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"paid"] || [[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusstr = [delegate.languageDict objectForKey:@"Item delivered"];
            [statusLabel setBackgroundColor:AppThemeColor];
            statusstr = [delegate.languageDict objectForKey:@"Claimed"];
//            [ratingView setHidden:NO];
//            [ratingCount setHidden:NO];
            [statusLabel setBackgroundColor:AppThemeColor];
            if ([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"rating"]floatValue]!=0)
            {
                [ratingView setHidden:NO];
                [ratingCount setHidden:NO];
            }

        }else if([[[myorderArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"shipped"]){
            statusstr = [delegate.languageDict objectForKey:@"Item shipped"];
            [statusLabel setBackgroundColor:soldOutColor];
        }
        [statusLabel setText:statusstr];
        statusLabel.layer.cornerRadius=3;
        statusLabel.layer.masksToBounds=YES;
        [statusLabel setFrame:CGRectMake(130,50, statusLabel.intrinsicContentSize.width+20,30)];
        if(textRect.size.height>20){
            [statusLabel setFrame:CGRectMake(130, 65, statusLabel.intrinsicContentSize.width+20,30)];
            
            [ratingView setFrame:CGRectMake(delegate.windowWidth-120,95,80,15)];
            [ratingCount setFrame:CGRectMake(delegate.windowWidth-35,97,35,15)];

        }
        [contentView addSubview:itemLabel];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [order_img setFrame:CGRectMake(delegate.windowWidth-120, 0, 120, 120)];
            [DateLabel setFrame:CGRectMake(10, 10, delegate.windowWidth-140, 20)];
            [itemLabel setFrame:CGRectMake(10, 30, delegate.windowWidth-140, 30)];
            if(textRect.size.height>20){
                [itemLabel setFrame:CGRectMake(10, 30, delegate.windowWidth-140, 40)];
            }
            [statusLabel setFrame:CGRectMake(delegate.windowWidth-130-(statusLabel.intrinsicContentSize.width+20), 60, statusLabel.intrinsicContentSize.width+20, 30)];
            if(textRect.size.height>20){
                [statusLabel setFrame:CGRectMake(delegate.windowWidth-130-(statusLabel.intrinsicContentSize.width+20), 75, statusLabel.intrinsicContentSize.width+20, 30)];
            }
            [ratingView setFrame:CGRectMake(45,95,80,15)];
            [ratingCount setFrame:CGRectMake(5,97,35,15)];

            [DateLabel setTextAlignment:NSTextAlignmentRight];
            [itemLabel setTextAlignment:NSTextAlignmentRight];
        }
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
    } @catch (NSException *exception) {
        NSLog(@"row:%ld",(long)indexPath.row);
        NSLog(@"myorderArray:%@",[myorderArray objectAtIndex:indexPath.row]);
    } @finally {
        
    }
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    delegate.myorderIndexpath=[NSString stringWithFormat:@"%ld",(long)indexPath.row];
    [delegate.myorderParticularArray replaceObjectAtIndex:0 withObject:[myorderArray objectAtIndex:indexPath.row]];
    [self orderDetailTapped:[myorderArray objectAtIndex:indexPath.row]];
}

#pragma  mark - Redirect to Promote Detail page

-(void) orderDetailTapped:(NSMutableArray*)myorderdetailArray
{
    MyOrderDetail * myOrderDetailObj = [[MyOrderDetail alloc]initWithNibName:@"MyOrderDetail" bundle:nil];
    [myOrderDetailObj loadorderDetailValues:myorderdetailArray :@"myOrder"];
    [self.navigationController pushViewController:myOrderDetailObj animated:YES];
    [myOrderDetailObj release];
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

@end
