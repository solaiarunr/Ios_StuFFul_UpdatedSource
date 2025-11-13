//
//  MessagePage.m
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "MessagePage.h"
#import "AppDelegate.h"
#import "MessageDetailPage.h"
#import "createPromotion.h"
#import "SDWebImage/UIImageView+WebCache.h"
#import "NSDate+DateMath.h"
#import "CheckoutPage.h"
#import "ProfileDetailPage.h"

@interface MessagePage ()

@end

@implementation MessagePage
@synthesize bannerView1;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    //initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    messagePageArray = [[NSMutableArray alloc]initWithCapacity:0];
    dateFormatter=[[NSDateFormatter alloc]init];
    
    //Appearance
    [self.navigationController.navigationBar setBarTintColor:[UIColor whiteColor]];
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }

    [self.view setBackgroundColor:BackGroundColor];
    
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    //Properties
    
    if (is_iPhoneX) {
        [messageTableView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-170)];//170,250
    }else{
        [messageTableView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-115)];//115.205
    }
    [messageTableView setBackgroundColor:BackGroundColor];
    refreshControl = [[UIRefreshControl alloc]init];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [messageTableView addSubview:refreshControl];
    [messageTableView addInfiniteScrollWithHandler:^(UITableView *tableView) {
        [self bottomrefreshTable:^{
        }];
    }];
    
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    //Fuction call
    [self noItemFindFunction];
//    [self configureBannerView];
    [messageTableView reloadData];
}

//add
-(void)configureBannerView{
    //Banner view
    [bannerMainView setHidden:NO];
    bannerMainView = [[[UIView alloc] init] autorelease];
    if (is_iPhoneX){
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 225, delegate.windowWidth, 50)];
    }else{
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 170, delegate.windowWidth, 50)];
    }
    [bannerMainView setBackgroundColor:whitecolor];
    [self.view addSubview:bannerMainView];
    CGFloat width = delegate.windowWidth;
    bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 50)];
    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
    NSString *admob = @"ca-app-pub-3940256099942544/2934735716";
    NSLog(@"valuesssadmob:%@",admob);
    //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:bannerView1];
    [bannerView1 loadRequest:[GADRequest request]];
}



#pragma  mark - view appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void)viewWillAppear:(BOOL)animated
{
    [delegate adminchecking];
    [self setNeedsStatusBarAppearanceUpdate];
    [delegate.tabViewControllerObj.tabBarController performSelectorOnMainThread:@selector(countUpdate) withObject:nil waitUntilDone:YES];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    //appearance
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    
    //Function call
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];    
    [self performSelectorOnMainThread:@selector(messagePageParsingFunction) withObject:nil waitUntilDone:YES];

    [super viewWillAppear:YES];
}


#pragma mark - NavigationBar view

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
    
    UIView * titleView = [[[UIView alloc]init]autorelease];
    [titleView setFrame:CGRectMake(50+[HSUtility adjustablePadding],0,delegate.windowWidth-100,44)];
    [titleView setBackgroundColor:[UIColor clearColor]];
    [leftNaviNaviButtonView addSubview:titleView];
    self.navigationController.view.backgroundColor = whitecolor;
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"chat"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(0+[HSUtility adjustablePadding],0,titleView.frame.size.width,44)];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [titleView addSubview:titleLabel];
    
   UIButton * backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
//    [leftNaviNaviButtonView addSubview:backBtn];

    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
}
-(void) backBtnClicked
{
    CheckoutPage * messageDetailPageObj = [[CheckoutPage alloc]initWithNibName:@"CheckoutPage" bundle:nil];
    //    [messageDetailPageObj setMessagedelegate:self];
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 150);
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nomessagefound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [messageTableView addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([messagePageArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];

}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];

}

#pragma mark - ParsingFunction

-(void) messagePageParsingFunction
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {
        
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
    [messagePageArray removeAllObjects];
    [messageTableView reloadData];
    
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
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
                        dispatch_async(dispatch_get_main_queue(),
                                       ^{
                                           NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                           [temp addEntriesFromDictionary:responseDictionary];
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                           
                            [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                            [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                            NSLog(@"messagePageArray:%@",messagePageArray);
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            [self checkIfhavsData];
                            [refreshControl endRefreshing];
                            [messageTableView finishInfiniteScroll];
                            [messageTableView reloadData];
                        });                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                            dispatch_async(dispatch_get_main_queue(),
                                           ^{

                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                               [self checkIfhavsData];
                                               [refreshControl endRefreshing];
                                               [messageTableView finishInfiniteScroll];
                                           });
                    }
                }
                else
                {
                    [self messagePageParsingFunction];
                }
            }];
            [dataTask resume];
    }
    }

}

#pragma mark  LoadMore and RefreshTable

//Pull to Refresh
- (void)refreshTable
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [messagePageArray removeAllObjects];
    [messageTableView reloadData];
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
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
                        dispatch_async(dispatch_get_main_queue(),
                                       ^{
                                           NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                           [temp addEntriesFromDictionary:responseDictionary];
                                           NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                           
                                           [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                                           [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                                           NSLog(@"messagePageArray:%@",messagePageArray);
                                           [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                           [self checkIfhavsData];
                                           [refreshControl endRefreshing];
                                           [messageTableView finishInfiniteScroll];
                                           [messageTableView reloadData];
                                       });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        @try {
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        }
                        @catch (NSException * e) {
                            NSLog(@"Exception: %@", e);
                        }
                        [self checkIfhavsData];
                        [refreshControl endRefreshing];
                        [messageTableView finishInfiniteScroll];
                    }
                }
            }];
            [dataTask resume];
    }
    }
    }
}

//Load More
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            if([messagePageArray count]%20==0 && [messagePageArray count]>=20)
            {
                
                {
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=%d&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],(int)[messagePageArray count]];
                    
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
                                dispatch_async(dispatch_get_main_queue(),
                                               ^{
                                                   NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                                   [temp addEntriesFromDictionary:responseDictionary];
                                                   NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                                   
                                                   [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                                                   [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                                                   NSLog(@"messagePageArray:%@",messagePageArray);
                                                   [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                                   [self checkIfhavsData];
                                                   [refreshControl endRefreshing];
                                                   [messageTableView finishInfiniteScroll];
                                                   [messageTableView reloadData];
                                               });
                                
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }
                            else
                            {
                                @try {
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                }
                                @catch (NSException * e) {
                                    NSLog(@"Exception: %@", e);
                                }
                                [self checkIfhavsData];
                                [refreshControl endRefreshing];
                                [messageTableView finishInfiniteScroll];
                            }
                        }
                    }];
                    [dataTask resume];
                }
                
            }
            else
            {
                [refreshControl endRefreshing];
                [messageTableView finishInfiniteScroll];
            }
            if(completion) {
                completion();
            }
        }
    }
    if(completion) {
        completion();
    }
    }
}



#pragma mark - TableViewDatasource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        
      
        NSString * commentStr = [[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"];
        CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
        if(commentLableSuggestionSize.height>20){
            return 105;
        }else{
            return 85;
        }
    }
    else
    {
        NSString * commentStr = [[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"];
        CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
        if(commentLableSuggestionSize.height>20){
            return 108;
        }else{
            return 88;
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [messagePageArray count];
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
    
    NSString *message = [NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"]];

    NSString * commentStr = message;
    NSRange r;
    while ((r = [commentStr rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
        commentStr = [commentStr stringByReplacingCharactersInRange:r withString:@""];
    commentStr =[commentStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    NSString * usernameStr =[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"full_name"]];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    UIScrollView * imageScroll = [[[UIScrollView alloc]init] autorelease];
    [imageScroll setFrame:CGRectMake(10,10,60,60)];
    
    UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
    [userImageview setFrame:CGRectMake(0,0,60,60)];
    [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [userImageview setContentMode:UIViewContentModeScaleAspectFill];
    userImageview.layer.cornerRadius = 30;
    userImageview.layer.masksToBounds=YES;
    if([usernameStr isEqualToString:@"Json Error"]){
        [userImageview setTag:0];
    }else{
        [userImageview setTag:[[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]intValue]];
    }
    [imageScroll addSubview:userImageview];
    [contentview addSubview:imageScroll];
    
    UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergestureAction:)];
    [userImageview addGestureRecognizer:usergesture];
    userImageview.userInteractionEnabled = YES;
    
    UIImageView * unreadImage = [[[UIImageView alloc]init]autorelease];
    [unreadImage setFrame:CGRectMake(delegate.windowWidth-50,5,35,35)];
    [unreadImage setBackgroundColor:clearcolor];
    unreadImage.layer.masksToBounds=YES;
   
    UILabel * usernameLable = [[[UILabel alloc]init]autorelease];
    [usernameLable setText:usernameStr];
    [usernameLable setFont:[UIFont fontWithName:appFontRegular size:20]];
    [usernameLable setTextAlignment:NSTextAlignmentLeft];
    [usernameLable setNumberOfLines:1];
    [usernameLable setTextColor:headercolor];
    [usernameLable setFrame:CGRectMake(85,10  ,delegate.windowWidth-150,25)];
    [usernameLable setBackgroundColor:clearcolor];
    [contentview addSubview:usernameLable];

    [contentview addSubview:unreadImage];
    
    
    UILabel * commentLable = [[[UILabel alloc] init]autorelease];
    UIFont *f = [UIFont fontWithName:appFontRegular size:16];
    commentLable.text = commentStr;
    commentLable.font = f;
    commentLable.numberOfLines = 2;
    commentLable.textColor = filterHeadercolor;
    [commentLable setBackgroundColor:clearcolor];
    [contentview addSubview:commentLable];
    
    CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
    if(commentLableSuggestionSize.height>20){
        [commentLable setFrame:CGRectMake(85,35,delegate.windowWidth-100,40)];
    }else{
        [commentLable setFrame:CGRectMake(85,35,delegate.windowWidth-100,20)];
    }
    double unixTimeStamp =[[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message_time"] doubleValue];
    NSTimeInterval timeInterval=unixTimeStamp;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
    NSString *dateString=[dateFormatter stringFromDate:date];
    
    UILabel * cmdTimeLable = [[[UILabel alloc] init]autorelease];
    UIFont *d = [UIFont fontWithName:appFontRegular size:14];
    [cmdTimeLable setText:[NSDate dateDiff:dateString]];
    cmdTimeLable.font = d;
    cmdTimeLable.lineBreakMode = NSLineBreakByWordWrapping;
    cmdTimeLable.numberOfLines = 0;
    cmdTimeLable.textColor = CommentDaysTextColor;
    [cmdTimeLable setBackgroundColor:clearcolor];
    [cmdTimeLable setFrame:CGRectMake(85,commentLable.frame.origin.y+commentLable.frame.size.height+2,delegate.windowWidth-100,15)];
    [contentview addSubview:cmdTimeLable];
    if(indexPath.row==0){
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth, cmdTimeLable.frame.origin.y+cmdTimeLable.frame.size.height+10)];
    }else{
        [contentview setFrame:CGRectMake(0,3,delegate.windowWidth, cmdTimeLable.frame.origin.y+cmdTimeLable.frame.size.height+10)];
    }
    [cell.contentView addSubview:contentview];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [imageScroll setFrame:CGRectMake(delegate.windowWidth-70,10,60,60)];
        [unreadImage setFrame:CGRectMake(10,5,35,35)];
        [usernameLable setFrame:CGRectMake(10, 10, delegate.windowWidth-90,25)];
        if(commentLableSuggestionSize.height>20){
            [commentLable setFrame:CGRectMake(10,35,delegate.windowWidth-90,40)];
        }else{
            [commentLable setFrame:CGRectMake(10,35,delegate.windowWidth-90,20)];
        }
        [cmdTimeLable setFrame:CGRectMake(10,commentLable.frame.origin.y+commentLable.frame.size.height+2,delegate.windowWidth-90,15)];
        [usernameLable setTextAlignment:NSTextAlignmentRight];
        [commentLable setTextAlignment:NSTextAlignmentRight];
        [cmdTimeLable setTextAlignment:NSTextAlignmentRight];
        
        UILabel * newlbl = [[[UILabel alloc]init]autorelease];
        [newlbl setText:usernameStr];
        [newlbl setFont:[UIFont fontWithName:appFontRegular size:10]];
        [newlbl setTextAlignment:NSTextAlignmentRight];
        [newlbl setNumberOfLines:1];
        [newlbl setTextColor:whitecolor];
        [newlbl setFrame:CGRectMake(5,5,20,25)];
        [newlbl setBackgroundColor:clearcolor];
        [newlbl setText:[delegate.languageDict objectForKey:@"new"]];
        
        if([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"] isEqualToString:@"0"] || [[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"] isEqualToString:[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]){
            [usernameLable setTextColor:headercolor];
            [unreadImage setImage:[UIImage imageNamed:@""]];
        }
        else{
            [usernameLable setTextColor:AppThemeColor];

        }
    }
    
    if ([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"type"]isEqualToString:@"image"])
    {
        [commentLable setText:[delegate.languageDict objectForKey: @"Shared an Image"]];
    }
    else if ([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"type"]isEqualToString:@"location"])
    {
        [commentLable setText:[delegate.languageDict objectForKey:@"Shared an Location"]];
    }else if ([[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"]]containsString:@".jpg"] || [[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"]]containsString:@".png"])
    {
        [commentLable setText:@"image.jpg"];
    }
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    
    
    if([[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"]] isEqualToString:@"0"] || [[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"]] isEqualToString:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]]){
        [usernameLable setTextColor:filterHeadercolor];
        [unreadImage setImage:[UIImage imageNamed:@""]];
        cmdTimeLable.textColor = filterHeadercolor;
        commentLable.textColor = filterHeadercolor;
        [usernameLable setFont:[UIFont fontWithName:appFontRegular size:20]];
        [commentLable setFont:[UIFont fontWithName:appFontRegular size:16]];
    }else{
        [usernameLable setTextColor:headercolor];
        cmdTimeLable.textColor = headercolor;
        commentLable.textColor = headercolor;
        [usernameLable setFont:[UIFont fontWithName:appFontBold size:20]];
        [commentLable setFont:[UIFont fontWithName:appFontBold size:16]];
    }
    
    return cell;
}

#pragma mark  TableViewDelegate

//Redirect to message Details page
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_name"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
    [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"full_name"]]];

    MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
    [messageDetailPageObj getChatId:messagePageArray index:(int)indexPath.row pageFrom:@"message"];
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];
}


#pragma mark - GestureAction Redirect to profile page

-(void)usergestureAction:(UITapGestureRecognizer *) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] intValue]==0){
        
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
        [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] ];
        [self.navigationController pushViewController:newprofilePageObj animated:NO];
    }
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [super dealloc];
}

@end
