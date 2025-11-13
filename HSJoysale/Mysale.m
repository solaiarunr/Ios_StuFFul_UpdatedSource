//
//  Mysale.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "Mysale.h"
#import "MysaleDetail.h"
#import "NSDate+DateMath.h"

@interface Mysale ()

@end

@implementation Mysale

- (void)viewDidLoad {
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    mysaleArray = [[NSMutableArray alloc] init];
    dateFormatter=[[NSDateFormatter alloc]init];
    refreshControl = [[UIRefreshControl alloc]init];
    
    //Appearance
    [self.view setBackgroundColor:BackGroundClearColor];
    [self.navigationController setNavigationBarHidden:NO];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    ;

    //Properties
    [mainView setBackgroundColor:BackGroundClearColor];
    [mainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight-120)];
    [mysaleTableview setBackgroundColor:BackGroundColor];
    [mysaleTableview reloadData];
    
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [mysaleTableview addSubview:refreshControl];
    mysaleTableview.alwaysBounceVertical = YES;
    if (is_iPhoneX) {
        [mysaleTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-160)];
    }else{
        [mysaleTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-115)];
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
    [mysaleTableview addSubview:loadingErrorViewBG];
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
        [self mysales:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:@"0" limit:@"20"];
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
-(void)viewWillAppear:(BOOL)animated{
    
    [self setNeedsStatusBarAppearanceUpdate];

    if(![delegate.mysaleIndexpath isEqualToString:@""] && [mysaleArray count]!=0){
        [mysaleArray replaceObjectAtIndex:[delegate.mysaleIndexpath intValue] withObject:[delegate.mysaleParticularArray objectAtIndex:0]];
        delegate.mysaleIndexpath=@"";
        [delegate.mysaleParticularArray replaceObjectAtIndex:0 withObject:@""];
        [mysaleTableview reloadData];
    }
    [super viewWillAppear:YES];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[[UIView alloc] init] autorelease];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [mysaleTableview addSubview:loadingErrorViewBG];
    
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nosalefound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [mysaleTableview addSubview:loadingErrorViewBG];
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
    [mysaleTableview finishInfiniteScroll];
    
}

#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([mysaleArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}



#pragma mark  CallingApiModal

-(void)mysales :(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id offset:(NSString *)offset limit:(NSString *)limit

    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@mysales",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=%@&limit=%@",restAuth,user_id,offset,limit];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSLog(@"SaleBaseUrl: %@",url);
        NSLog(@"SalesBaseParams: %@",userUpdate);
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
                    NSLog(@"SalesBaseResponse: %@",responseDictionary);
                    NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
                    [dict addEntriesFromDictionary:responseDictionary];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                        {
                            [dict addEntriesFromDictionary: [delegate.defensiveClassObj mysaleParsing:dict]];
                        }
                        if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
                            [mysaleArray addObjectsFromArray:[dict objectForKey:@"result"]];
                        }
                        if([mysaleArray count]%20 == 0 && [mysaleArray count]>=20)
                        {
                            [mysaleTableview addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                [self bottomrefreshTable:^{
                                }];
                            }];
                        }
                        [mysaleTableview reloadData];
                        NSLog(@"mysaleArray:%@",mysaleArray);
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
    [mysaleArray removeAllObjects];
    [mysaleTableview reloadData];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self mysales:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:@"0" limit:@"20"];
    }
}

- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([mysaleArray count]%20 == 0 && [mysaleArray count]>=20)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            [self mysales:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:[NSString stringWithFormat:@"%d",(int)[mysaleArray count]] limit:@"20"];
        }
    }
    if(completion) {
        completion();
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }
    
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
    return [mysaleArray count];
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
    @try {
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:whitecolor];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 120)];
        
        UIImageView *order_img = [[[UIImageView alloc] init] autorelease];
        [order_img sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]]];
        [order_img setContentMode:UIViewContentModeScaleAspectFit];
        [order_img setFrame:CGRectMake(0, 0, 120, 120)];
        [contentView addSubview:order_img];
        
        double unixTimeStamp1 = [[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"saledate"] doubleValue];
        NSTimeInterval _interval=unixTimeStamp1;
        NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
        NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
        [_formatter setLocale:[NSLocale currentLocale]];
        [_formatter setDateFormat:@"MMM dd yyyy"];
        NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
        NSString * statusStr=@"";
       /* if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            statusStr = [NSString stringWithFormat:@"CANCELED ON %@",_date];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"pending"] || [[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"processing"]){
            statusStr = [NSString stringWithFormat:@"ORDER ON %@",_date];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"paid"] || [[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"delivered"]){
            statusStr = [NSString stringWithFormat:@"DELIVERED ON %@",_date];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusStr = [NSString stringWithFormat:@"CLAIMED ON %@",_date];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"shipped"]){
            statusStr = [NSString stringWithFormat:@"SHIPPED ON %@",_date];
        }*/
        statusStr = [NSString stringWithFormat:@"%@ %@",_date,[delegate.languageDict valueForKey:@"ORDER ON"]];
        NSLog(@"updatetimestamp:%@",_date);
        UILabel * DateLabel = [[[UILabel alloc] init] autorelease];
        [DateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [DateLabel setTextColor:filterHeadercolor];
        [DateLabel setFrame:CGRectMake(130, 10, delegate.windowWidth-140, 20)];
        [DateLabel setText:[statusStr uppercaseString]];
        [contentView addSubview:DateLabel];
        
        CGRect textRect = [[delegate attributestringtostring:[[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"itemname"]] boundingRectWithSize: CGSizeMake(delegate.windowWidth-140, 10000000) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];
        NSLog(@"row:%ld",(long)indexPath.row);
        NSLog(@"textRect:%f",textRect.size.height);
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[delegate attributestringtostring:[[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"orderitems"] objectForKey:@"itemname"]]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(130, 22, delegate.windowWidth-140, 30)];
        [itemLabel setNumberOfLines:2];
        if(textRect.size.height>20){
            [itemLabel setFrame:CGRectMake(130, 22, delegate.windowWidth-140, 40)];
        }
        UILabel * statusLabel = [[[UILabel alloc] init] autorelease];
        [statusLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [statusLabel setTextColor:whitecolor];
        [statusLabel setTextAlignment:NSTextAlignmentCenter];
        [contentView addSubview:statusLabel];
        NSString * statusstr=@"";
        
        
       /* TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:AppThemeColor];
        ratingView.contentMode = UIViewContentModeScaleAspectFill;
        ratingView.maxRating = 5;
        ratingView.minRating = 0;
        ratingView.rating = [[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"rating"]floatValue];
        ratingView.editable = NO;
        ratingView.halfRatings = YES;
        ratingView.floatRatings = YES;
        [contentView addSubview:ratingView];
        
        
        UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
        [ratingCount setText:[NSString stringWithFormat:@"(%@)",[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"rating"]]];
        [ratingCount setFont:[UIFont fontWithName:appFontRegular size:15]];
        [ratingCount setTextAlignment:NSTextAlignmentLeft];
        [ratingCount setNumberOfLines:1];
        [ratingCount setTextColor:headercolor];
        [ratingCount setBackgroundColor:clearcolor];
        [contentView addSubview:ratingCount];
        
        [ratingView setHidden:YES];
        [ratingCount setHidden:YES];*/

        
        if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            statusstr = [delegate.languageDict objectForKey:@"Order Canceled"];
            [statusLabel setBackgroundColor:redcolor];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"pending"]){
            statusstr = [delegate.languageDict objectForKey:@"Pending"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"processing"]){
            statusstr = [delegate.languageDict objectForKey:@"Under Processing"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"delivered"]){
            statusstr = [delegate.languageDict objectForKey:@"Item delivered"];
            [statusLabel setBackgroundColor:AppThemeColor];
//            [ratingView setHidden:NO];
//            [ratingCount setHidden:NO];

        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"paid"]){
            statusstr = [delegate.languageDict objectForKey:@"Paid"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusstr = [delegate.languageDict objectForKey:@"Claimed"];
            [statusLabel setBackgroundColor:AppThemeColor];
//            [ratingView setHidden:NO];
//            [ratingCount setHidden:NO];

        }else if([[[mysaleArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"shipped"]){
            statusstr = [delegate.languageDict objectForKey:@"Item shipped"];
            [statusLabel setBackgroundColor:soldOutColor];
        }
        [statusLabel setText:statusstr];
        statusLabel.layer.cornerRadius=3;
        statusLabel.layer.masksToBounds=YES;
        [statusLabel setFrame:CGRectMake(130,50, statusLabel.intrinsicContentSize.width+20, 30)];
        if(textRect.size.height>20){
            [statusLabel setFrame:CGRectMake(130,65, statusLabel.intrinsicContentSize.width+20, 30)];
            
//            [ratingView setFrame:CGRectMake(delegate.windowWidth-110,95,70,15)];
//            [ratingCount setFrame:CGRectMake(delegate.windowWidth-35,97,35,15)];

        }
        [contentView addSubview:itemLabel];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [order_img setFrame:CGRectMake(delegate.windowWidth-120, 0, 120, 120)];
            [DateLabel setFrame:CGRectMake(10, 10, delegate.windowWidth-140, 20)];
            [itemLabel setFrame:CGRectMake(10, 30, delegate.windowWidth-140, 30)];
            if(textRect.size.height>20){
                [itemLabel setFrame:CGRectMake(10, 30, delegate.windowWidth-140, 40)];
            }
            [statusLabel setFrame:CGRectMake(delegate.windowWidth-130-(statusLabel.intrinsicContentSize.width+20),50, statusLabel.intrinsicContentSize.width+20, 30)];
            if(textRect.size.height>20){
                [statusLabel setFrame:CGRectMake(delegate.windowWidth-130-(statusLabel.intrinsicContentSize.width+20),65, statusLabel.intrinsicContentSize.width+20, 30)];
            }
            
//            [ratingView setFrame:CGRectMake(45,95,70,15)];
//            [ratingCount setFrame:CGRectMake(5,97,35,15)];
            
            [DateLabel setTextAlignment:NSTextAlignmentRight];
            [itemLabel setTextAlignment:NSTextAlignmentRight];
        }
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
    } @catch (NSException *exception) {
        NSLog(@"row:%ld",(long)indexPath.row);
        NSLog(@"mysaleArray:%@",[mysaleArray objectAtIndex:indexPath.row]);
    } @finally {
        
    }
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    delegate.mysaleIndexpath=[NSString stringWithFormat:@"%ld",(long)indexPath.row];
    [delegate.mysaleParticularArray replaceObjectAtIndex:0 withObject:[mysaleArray objectAtIndex:indexPath.row]];
    [self orderDetailTapped:[mysaleArray objectAtIndex:indexPath.row]];
}

#pragma  mark - Redirect to Promote Detail page

-(void) orderDetailTapped:(NSMutableArray*)myorderdetailArray
{
    MysaleDetail * mysaleDetailObj = [[MysaleDetail alloc]initWithNibName:@"MysaleDetail" bundle:nil];
    [mysaleDetailObj loadorderDetailValues:myorderdetailArray :@"mysale"];
    [self.navigationController pushViewController:mysaleDetailObj animated:YES];
    [mysaleDetailObj release];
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
