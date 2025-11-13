//
//  ReviewDetailPage.m
//  HSJoysale
//
//  Created by BTMani on 16/01/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import "ReviewDetailPage.h"
#import "AppDelegate.h"
#import "ProfileDetailPage.h"

@interface ReviewDetailPage ()

@end

@implementation ReviewDetailPage

- (void)viewDidLoad {
    [super viewDidLoad];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    myreviewArray = [[NSMutableArray alloc]initWithCapacity:0];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    //Functionality
    tempUserId = [delegate.userIDArray objectAtIndex:0];
    [self.view setBackgroundColor:BackGroundColor];

    
    refreshControl = [[UIRefreshControl alloc]init];
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [reviewTableView addSubview:refreshControl];


    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 53, 320, 515);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    
//    UIImageView *loadingErrorImageView = [[[UIImageView alloc]init] autorelease];
//    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 200);
//    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
//    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
//    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
//    [loadingErrorViewBG addSubview:loadingErrorImageView];
//    [reviewTableView addSubview:loadingErrorViewBG];
    [self noItemFindFunction];
    [loadingErrorViewBG setHidden:YES];

    [self myreview:apiusername api_password:apipassword user_id:tempUserId offset:0 limit:@"20"];
    
    [self settingFrame];
    // Do any additional setup after loading the view from its nib.
}
#pragma mark ApiCalling
-(void)myreview :(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id offset:(NSString *)offset limit:(NSString *)limit {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getreview",restSiteURL];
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
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableDictionary * dict = [[[NSMutableDictionary alloc]init] autorelease];
                        [dict addEntriesFromDictionary:responseDictionary];
                        if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                        {
                            dict = [delegate.defensiveClassObj myreviewPasrsing:dict];
                        }
                        if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
                            [myreviewArray addObjectsFromArray:[dict objectForKey:@"result"]];
                        }
                        if([myreviewArray count]%20 == 0 && [myreviewArray count]>=20)
                        {
                            [reviewTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                [self bottomrefreshTable:^{
                                }];
                            }];
                        }
                        [reviewTableView reloadData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [self checkIfhavsData];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else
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
    [reviewTableView finishInfiniteScroll];
    
}


#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[[UIView alloc] init] autorelease];
    loadingErrorViewBG.frame = CGRectMake(0, -5, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [reviewTableView addSubview:loadingErrorViewBG];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100,50, 200, 150);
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
    //no reviews yet
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noreviewyet"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [reviewTableView addSubview:loadingErrorViewBG];
}
-(void) settingFrame
{
    [reviewTableView setFrame:CGRectMake(0,5,delegate.windowWidth, delegate.windowHeight)];
    [reviewTableView setBackgroundColor:BackGroundColor];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - TableViewDelagate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    float sizeValue = 40+40;
    
    double unixTimeStamp1 = [[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"created_date"] doubleValue];
    NSTimeInterval _interval=unixTimeStamp1;
    NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
    NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
    [_formatter setLocale:[NSLocale currentLocale]];
    [_formatter setDateFormat:@"MMM dd yyyy"];
    NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];

    
    NSString * boughtText = [NSString stringWithFormat:@"%@ %@ %@ %@ %@",[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"full_name"],[delegate.languageDict objectForKey:@"bought"],[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"item_name"],[delegate.languageDict objectForKey:@"on"],_date];
    
    CGSize boughtSize = [delegate.sizeMakeClass lableSuggetionSize:boughtText font:[UIFont fontWithName:appFontRegular size:12] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];


    
    NSString * ratingHeaderText = [NSString stringWithFormat:@"%@",[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"review_title"]];
    //
    CGSize ratingHeaderSize = [delegate.sizeMakeClass lableSuggetionSize:ratingHeaderText font:[UIFont fontWithName:appFontBold size:13] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];
    
    NSString * ratingDescriptionText = [[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"review_des"];
    CGSize ratingDescSize = [delegate.sizeMakeClass lableSuggetionSize:ratingDescriptionText font:[UIFont fontWithName:appFontRegular size:12] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];

    
        return sizeValue+boughtSize.height+ratingHeaderSize.height+ratingDescSize.height;
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [myreviewArray count];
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    //
    
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    UIImageView * userImageView = [[[UIImageView alloc]init]autorelease];
    [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];

    [userImageView setContentMode:UIViewContentModeScaleAspectFill];
    [userImageView.layer setMasksToBounds:YES];
    [userImageView setFrame:CGRectMake(10,10,50,50)];
    [userImageView.layer setCornerRadius:25];
    [contentview addSubview:userImageView];
    
    
    UIButton *proBtn = [[[UIButton alloc]init]autorelease];
    proBtn.frame = userImageView.frame;
    [proBtn addTarget:self action:@selector(usergesterAction:) forControlEvents:UIControlEventTouchUpInside];
    [proBtn setBackgroundColor:[UIColor clearColor]];
    [proBtn setTag:[[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]intValue]];
    [contentview addSubview:proBtn];

    
    UILabel * nameLabel = [UILabel new];
    [nameLabel setTextColor:headercolor];
    nameLabel.backgroundColor = [UIColor clearColor];
    nameLabel.text = [[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"full_name"];
    [nameLabel setFont:[UIFont fontWithName:appFontBold size:17]];
    [nameLabel setFrame:CGRectMake(70,10,delegate.windowWidth-80,20)];
    [contentview addSubview:nameLabel];


    TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
    ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
    ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
    ratingView.contentMode = UIViewContentModeScaleAspectFill;
    ratingView.maxRating = 5;
    ratingView.minRating = 0;
    ratingView.rating = [[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"rating"]floatValue];
    ratingView.editable = NO;
    ratingView.halfRatings = YES;
    ratingView.floatRatings = YES;
    
    [ratingView setFrame:CGRectMake(70,nameLabel.frame.size.height+nameLabel.frame.origin.y,80,15)];

    [contentview addSubview:ratingView];
    
    double unixTimeStamp1 = [[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"created_date"] doubleValue];
    NSTimeInterval _interval=unixTimeStamp1;
    NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
    NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
    [_formatter setLocale:[NSLocale currentLocale]];
    [_formatter setDateFormat:@"MMM dd yyyy"];
    NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
    
    
    NSString * boughtText = [NSString stringWithFormat:@"%@ %@ %@ %@ %@",[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"full_name"],[delegate.languageDict objectForKey:@"bought"],[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"item_name"],[delegate.languageDict objectForKey:@"on"],_date];

    CGSize boughtSize = [delegate.sizeMakeClass lableSuggetionSize:boughtText font:[UIFont fontWithName:appFontRegular size:12] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];
    UILabel * purchaseLabel = [UILabel new];
    [purchaseLabel setTextColor:LightTextColor];
    [purchaseLabel setNumberOfLines:0];
    purchaseLabel.backgroundColor = [UIColor clearColor];
    purchaseLabel.text = boughtText;
    [purchaseLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [purchaseLabel setFrame:CGRectMake(70,ratingView.frame.size.height+ratingView.frame.origin.y+5,delegate.windowWidth-80,boughtSize.height)];
    [contentview addSubview:purchaseLabel];
    
    UIView * lineView = [UIView new];
    [lineView setFrame:CGRectMake(70,purchaseLabel.frame.size.height+purchaseLabel.frame.origin.y+5,delegate.windowWidth-70,0.7)];
    [lineView setBackgroundColor:lineviewColor];
    [contentview addSubview:lineView];
    
    NSString * ratingHeaderText = [NSString stringWithFormat:@"%@",[[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"review_title"]];
    
    

    CGSize ratingHeaderSize = [delegate.sizeMakeClass lableSuggetionSize:ratingHeaderText font:[UIFont fontWithName:appFontBold size:13] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];
    
    UILabel * ratingHeaderLbl = [UILabel new];
    [ratingHeaderLbl setTextColor:headercolor];
    [ratingHeaderLbl setNumberOfLines:0];
    ratingHeaderLbl.backgroundColor = [UIColor clearColor];
    ratingHeaderLbl.text = ratingHeaderText;
    [ratingHeaderLbl setFont:[UIFont fontWithName:appFontBold size:13]];
    [ratingHeaderLbl setFrame:CGRectMake(70,lineView.frame.size.height+lineView.frame.origin.y+5,delegate.windowWidth-80,ratingHeaderSize.height)];
    [contentview addSubview:ratingHeaderLbl];
    
    NSString * ratingDescriptionText = [[myreviewArray objectAtIndex:indexPath.row]objectForKey:@"review_des"];
    CGSize ratingDescSize = [delegate.sizeMakeClass lableSuggetionSize:ratingDescriptionText font:[UIFont fontWithName:appFontRegular size:12] lableWidth:delegate.windowWidth-80 lableHeight:MAXFLOAT];

    UILabel * ratingDescribtionLbl = [UILabel new];
    [ratingDescribtionLbl setTextColor:LightTextColor];
    [ratingDescribtionLbl setNumberOfLines:0];
    ratingDescribtionLbl.backgroundColor = [UIColor clearColor];
    ratingDescribtionLbl.text = ratingDescriptionText;
    [ratingDescribtionLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [ratingDescribtionLbl setFrame:CGRectMake(70,ratingHeaderLbl.frame.size.height+ratingHeaderLbl.frame.origin.y+5,delegate.windowWidth-80,ratingDescSize.height)];
    [contentview addSubview:ratingDescribtionLbl];

    if([delegate.languageSelected isEqualToString:@"Arabic"]){
//        [userImageView setFrame:CGRectMake(delegate.windowWidth-60,10,50,50)];
//        proBtn.frame = userImageView.frame;
//
//        [nameLabel setFrame:CGRectMake(10,10,delegate.windowWidth-80,20)];
        [nameLabel setTextAlignment:NSTextAlignmentRight];
//        [ratingView setFrame:CGRectMake(delegate.windowWidth-80-70,nameLabel.frame.size.height+nameLabel.frame.origin.y,80,15)];
//        [purchaseLabel setFrame:CGRectMake(10,ratingView.frame.size.height+ratingView.frame.origin.y+5,delegate.windowWidth-80,boughtSize.height)];
//        [purchaseLabel setTextAlignment:NSTextAlignmentRight];
//        [lineView setFrame:CGRectMake(10,purchaseLabel.frame.size.height+purchaseLabel.frame.origin.y+5,delegate.windowWidth-70,0.7)];
//
//        [ratingHeaderLbl setFrame:CGRectMake(10,lineView.frame.size.height+lineView.frame.origin.y+5,delegate.windowWidth-80,ratingHeaderSize.height)];
        [ratingHeaderLbl setTextAlignment:NSTextAlignmentRight];
//        [ratingDescribtionLbl setFrame:CGRectMake(10,ratingHeaderLbl.frame.size.height+ratingHeaderLbl.frame.origin.y+5,delegate.windowWidth-80,ratingDescSize.height)];
        [ratingDescribtionLbl setTextAlignment:NSTextAlignmentRight];
//
        
            [ratingDescribtionLbl setTransform:CGAffineTransformMakeScale(-1, 1)];
            [userImageView setTransform:CGAffineTransformMakeScale(-1, 1)];
            [ratingHeaderLbl setTransform:CGAffineTransformMakeScale(-1, 1)];
            [purchaseLabel setTransform:CGAffineTransformMakeScale(-1, 1)];
            [ratingView setTransform:CGAffineTransformMakeScale(-1, 1)];
            [proBtn setTransform:CGAffineTransformMakeScale(-1, 1)];
            [nameLabel setTransform:CGAffineTransformMakeScale(-1, 1)];
    }

    [contentview setFrame:CGRectMake(0,5,delegate.windowWidth,ratingDescribtionLbl.frame.size.height+ratingDescribtionLbl.frame.origin.y+10)];
    [contentview setBackgroundColor:whitecolor];

    
        
    [cell.contentView addSubview:contentview];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}

#pragma mark  TableViewDataSource

//Redirect to message Detail page

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
}

-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}

-(void)usergesterAction:(id) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)[sender tag]]intValue]==0){
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        

    }else{
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)[sender tag]]];
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        
            [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender tag]]];
        
        [self.navigationController pushViewController:newprofilePageObj animated:NO];
    }
}


#pragma mark - WSDL DelegateMethod

//proxy finished, (id)data is the object of the relevant method service
-(void)proxyRecievedError:(NSException*)ex InMethod:(NSString*)method{
    NSLog(@"Exeption in service %@",method);
    
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
//    [self checkIfhavsData];
}
//proxy finished, (id)data is the object of the relevant method service
-(void)proxydidFinishLoadingData:(id)data InMethod:(NSString*)method{
    NSLog(@"Service %@ Done!",method);
    NSLog(@"Data: %@",data);
    
    NSMutableDictionary * dict = [[[NSMutableDictionary alloc]init] autorelease];
    [dict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:[data dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil]];
    if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
    {
        dict = [delegate.defensiveClassObj myreviewPasrsing:dict];
    }else if([[dict objectForKey:@"status"]isEqualToString:@"error"]){
        [HSUtility adminDisable];
    }
    if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
        [myreviewArray addObjectsFromArray:[dict objectForKey:@"result"]];
    }
    if([myreviewArray count]%20 == 0 && [myreviewArray count]>=20)
    {
        [reviewTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
            [self bottomrefreshTable:^{
            }];
        }];
    }
    [reviewTableView reloadData];
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [self checkIfhavsData];
}

#pragma  mark RefreshTable
- (void)refreshTable
{
    [myreviewArray removeAllObjects];
    [reviewTableView reloadData];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self myreview:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:0 limit:@"20"];
    }
}
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([myreviewArray count]%20 == 0 && [myreviewArray count]>=20)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            [self myreview:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] offset:[NSString stringWithFormat:@"%d",(int)[myreviewArray count]] limit:@"20"];
        }
    }
    if(completion) {
        completion();
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }

}
#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([myreviewArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}



/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
