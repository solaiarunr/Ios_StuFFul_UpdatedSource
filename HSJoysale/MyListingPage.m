//
//  MyListingPage.m
//  HSJoysale
//
//  Created by BTMani on 23/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
/*
 * Listing shows particular users posted product, It may b own product or other user products
 * profile page> My listing Tab
 */

#import "MyListingPage.h"
#import "ItemDetailPage.h"
#import <Lottie/Lottie.h>

@interface MyListingPage ()

@end

@implementation MyListingPage

#pragma mark - View Load

- (void)viewDidLoad {
    
    //initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    refreshControl = [[UIRefreshControl alloc] init];
    
    //Appearance
    isOpenEnabled = false;
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];


    //Local Initalization
    
    loadingErrorViewBG = [[UIView alloc]init];
    mylistingArray  = [[NSMutableArray alloc]init];
    
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-165)];
    MainView.layer.masksToBounds=YES;
    
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [listProductTableView addSubview:loadingErrorViewBG];
    
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [listProductTableView addSubview:refreshControl];

    [listProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-185)];
    [listProductTableView reloadData];
    [listProductTableView setBackgroundColor:BackGroundColor];
    listProductTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    listProductTableView.separatorColor = [UIColor clearColor];
    listProductTableView.alwaysBounceVertical = YES;
    
    //Functionality
    if (delegate.userIDArray == nil || [delegate.userIDArray count] > 0) {
        tempUserId = [delegate.userIDArray objectAtIndex:0];
    }
    
    //Function Call
    [self noItemFindFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [mylistingArray removeAllObjects];
    [self performSelectorOnMainThread:@selector(loadingUserAddedData) withObject:nil waitUntilDone:YES];
    [super viewDidLoad];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleNotification:)
                                                     name:@"NotificationIdentifier"
                                                   object:nil];                 //MARK: QA Fixes
}

#pragma mark View Will Appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
- (void)handleNotification:(NSNotification *)notification {                                     //MARK: QA Fixes
    // Step 2a: Update your data source

    // Step 2b: Reload the table view
    dispatch_async(dispatch_get_main_queue(), ^{
        [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:tempUserId sorting_id:@"1" offset:@"0" limit:@"10" lat:@"0" lon:@"0" posted_within:@"0"distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    });
}
-(void) viewWillAppear:(BOOL)animated
{
    [self setNeedsStatusBarAppearanceUpdate];

    isOpenEnabled = false;

    //Appearance
    if([delegate.deleteProduct isEqualToString:@"YES"] || [delegate.promoteProduct isEqualToString:@"YES"]){
        delegate.deleteProduct =@"";
        delegate.promoteProduct =@"";
     //   [self loadingIndicator];
        [mylistingArray removeAllObjects];

        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self performSelectorOnMainThread:@selector(loadingUserAddedData) withObject:nil waitUntilDone:YES];
    }
//    [delegate adminchecking];
    if ([delegate.userIDArray count]==0)
    {
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }
    pulltoRefresh = YES;
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];
    [listProductTableView reloadData];
    [super viewWillAppear:animated];
    [self loadingUserData];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, 50, 200, 150);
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nolistingfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [listProductTableView addSubview:loadingErrorViewBG];
}

#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([mylistingArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
        [listProductTableView setBackgroundColor:[UIColor clearColor]];
        [self.view bringSubviewToFront:listProductTableView];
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
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, 50, 30, 30)];
    [_multiColorLoader startAnimation];
   // [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
    [self.view bringSubviewToFront:_multiColorLoader];

}

-(void) startLoadig
{
    [listProductTableView setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [listProductTableView setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [refreshControl endRefreshing];
    [listProductTableView finishInfiniteScroll];
}

#pragma mark - PullDown Refresh
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([mylistingArray count]%10==0 && [mylistingArray count]>=10)
    {
    [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:tempUserId sorting_id:@"1" offset:[NSString stringWithFormat:@"%d",(int)[mylistingArray count]] limit:@"10" lat:@"0" lon:@"0" posted_within:@"0"distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    if(completion)
    {
        completion();
    }
    }else{
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }
}

- (void)refreshTable
{
//    [delegate adminchecking];
    pulltoRefresh = NO;
//    [mylistingArray removeAllObjects];
//    [listProductTableView reloadData];
    [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:tempUserId sorting_id:@"1" offset:@"0" limit:@"10" lat:@"0" lon:@"0" posted_within:@"0"distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
}





-(void) loadingUserData
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=nil)
    {
        [[NSUserDefaults standardUserDefaults]synchronize];
        userIDValue =[[NSMutableArray alloc]initWithCapacity:0];
        [userIDValue addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }
}

#pragma mark - CallingApiModal

-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString*)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=nil)
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type];
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@",restAuth,type,price,search_key,category_id,subcategory_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type];
        }
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
    NSLog(@"MyListing Api:%@", url);
    NSLog(@"MyListing Params:%@",userUpdate);
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if ([offset  isEqual: @"0"]) {
                [mylistingArray removeAllObjects];
            }
            
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                [defaultDict addEntriesFromDictionary:responseDictionary];
                [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:defaultDict type:@""]];
                
                // [self stopLoading];
                
                NSLog(@"MyListing Response: %@",responseDictionary);
                if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"])
                {
                    [mylistingArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                if([mylistingArray count]%10==0 && [mylistingArray count]>=10){
                    typeof(self) weakSelf = self;
                    [listProductTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                        [weakSelf bottomrefreshTable:^{
                        }];
                    }];
                }
                pulltoRefresh = YES;
                
                dispatch_async(dispatch_get_main_queue(), ^{
                [listProductTableView reloadData];
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                [self checkIfhavsData];
                [refreshControl endRefreshing];
                [listProductTableView finishInfiniteScroll];
                });

            }
        }];
        [dataTask resume];
}


-(void) loadingUserAddedData
{
    @try
    {
//        [mylistingArray removeAllObjects];
//        [listProductTableView reloadData];
        [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:tempUserId sorting_id:@"1" offset:@"0" limit:@"10" lat:@"" lon:@"" posted_within:@"0"distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    } @catch (NSException *exception) {
    } @finally {
    }
}


#pragma mark - UITable datasource and delegate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row!=([mylistingArray count]/2)+([mylistingArray count]%2)){
        return ((delegate.windowWidth/2))-5;
    }else{
        return ((delegate.windowWidth/2))+5;
    }
    return ((delegate.windowWidth/2))-5;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
  return ([mylistingArray count]/2)+([mylistingArray count]%2);
}

//UITableViewCell

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *identifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (cell == nil)
    {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    //[self stopLoading];

    @try {
        int indexrow = (int) indexPath.row * 2;
        
   
        
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:BackGroundColor];
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,((delegate.windowWidth/2))-5)];
        contentview.layer.masksToBounds=YES;
        
        
        UIImageView * LikedProductImgView = [[[UIImageView alloc]init]autorelease];
        [LikedProductImgView setFrame:CGRectMake(10,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
        [LikedProductImgView setBackgroundColor:[UIColor clearColor]];
        LikedProductImgView.layer.borderWidth = 0;
        LikedProductImgView.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [LikedProductImgView setUserInteractionEnabled:YES];
        [LikedProductImgView setContentMode:UIViewContentModeScaleAspectFill];
        LikedProductImgView.layer.masksToBounds=YES;
        LikedProductImgView.layer.cornerRadius = 5.0f;
        LikedProductImgView.clipsToBounds = YES;
        
        if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
            NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"]];
            [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@""]];
        }else{
            if([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"photos"] count]>0){
                [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[mylistingArray objectAtIndex:indexrow]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            }else{
                [LikedProductImgView setImage:[UIImage imageNamed:@"defaultuser"]];
            }
        }
        [contentview addSubview:LikedProductImgView];
//        //MARK: Lottie,QA Fixes
//        UIView * backView = [[[UIView alloc]init]autorelease];
//        [backView setFrame:CGRectMake(0,0,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
//        [backView setBackgroundColor:[UIColor clearColor]];
//        [backView setHidden:YES];
//        [LikedProductImgView addSubview:backView];
//
//        UILabel * processing = [[[UILabel alloc]init]autorelease];
//        processing.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-45,(LikedProductImgView.frame.size.height/2)+20,
//                                      100, 20); // Set the frame as per your requirements
//        [processing setText:@"Processing..."];
//        [backView addSubview:processing];
//
//
//
//        LOTAnimationView *animationView = [LOTAnimationView animationNamed:@"Processing"];                  //MARK: QA Fixes
//        animationView.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-35,(LikedProductImgView.frame.size.height/2)-45, 70, 70); // Set the frame as per your requirements
//        animationView.loopAnimation = YES; // Set to YES if you want the animation to loop
//        [backView addSubview:animationView];
   //     [animationView play];
        
//        if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
//            NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]);
//            if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]isEqualToString:@"1"]){
//                [backView setHidden:YES];
//                [animationView stop];
//            }else{
//                [backView setHidden:NO];
//                [animationView play];
//            }
//        }
        
        if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
            UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
            [playIconView setFrame:CGRectMake((LikedProductImgView.frame.size.width/2) -20,(LikedProductImgView.frame.size.height/2)-20, 40, 40)];
            [playIconView setImage:[UIImage imageNamed:@"product_play"]];
            [LikedProductImgView addSubview:playIconView];
            
            UIView * backView = [[[UIView alloc]init]autorelease];
            [backView setFrame:CGRectMake(0,0,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
            [backView setBackgroundColor:[UIColor clearColor]];
            [backView setHidden:YES];
            [LikedProductImgView addSubview:backView];
            
            UILabel * processing = [[[UILabel alloc]init]autorelease];
            processing.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-45,(LikedProductImgView.frame.size.height/2)+20,
                                          100, 20); // Set the frame as per your requirements
            [processing setText:@"Processing..."];
            [backView addSubview:processing];
            
            
            
            LOTAnimationView *animationView = [LOTAnimationView animationNamed:@"Processing"];                  //MARK: QA Fixes
            animationView.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-35,(LikedProductImgView.frame.size.height/2)-45, 70, 70); // Set the frame as per your requirements
            animationView.loopAnimation = YES; // Set to YES if you want the animation to loop
            [backView addSubview:animationView];
            [animationView play];
            
            NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]);
            if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]isEqualToString:@"1"]){
                [backView setHidden:YES];
                [animationView stop];
            }else{
                [backView setHidden:NO];
                [animationView play];
            }
        }
        
        UIButton * LikedProductBtnOne = [UIButton buttonWithType:UIButtonTypeCustom];
        [LikedProductBtnOne setFrame:CGRectMake(0,0,contentview.frame.size.width/2,150)];
        [LikedProductBtnOne addTarget:self action:@selector(selectedproduct:) forControlEvents:UIControlEventTouchUpInside];
        [LikedProductBtnOne setTag:(int)indexrow];
        [contentview addSubview:LikedProductBtnOne];
        
        UILabel * productType = [[UILabel alloc] init];
        [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
        [productType setTextColor:whitecolor];
        [productType setBackgroundColor:clearcolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        if([[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                [productType setText:[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]]];
                if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                    
                }
            }else{
                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
            }
        }else{
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
        }
        [productType setFrame:CGRectMake(LikedProductImgView.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
        [contentview addSubview:productType];
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [LikedProductImgView setTransform:CGAffineTransformMakeScale(-1, 1)];
        }
        
        UIImageView * LikedProductImgViewOne = [[[UIImageView alloc]init]autorelease];
        [LikedProductImgViewOne setFrame:CGRectMake(((contentview.frame.size.width/2))+5,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
        [LikedProductImgViewOne setBackgroundColor:[UIColor clearColor]];
        LikedProductImgViewOne.layer.borderWidth = 0;
        LikedProductImgViewOne.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [LikedProductImgViewOne setUserInteractionEnabled:YES];
        [LikedProductImgViewOne setContentMode:UIViewContentModeScaleAspectFill];
        LikedProductImgViewOne.layer.masksToBounds=YES;
        LikedProductImgViewOne.layer.cornerRadius = 5.0f;
        LikedProductImgViewOne.clipsToBounds = YES;
        
        
        //MARK: Lottie,QA Fixes
//        UIView * backView1 = [[[UIView alloc]init]autorelease];
//        [backView1 setFrame:CGRectMake(0,0,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
//        [backView setBackgroundColor:[UIColor clearColor]];
//        [backView setHidden:YES];
//        [LikedProductImgViewOne addSubview:backView];
        
//        UILabel * processing = [[[UILabel alloc]init]autorelease];
//        processing.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-45,(LikedProductImgView.frame.size.height/2)+20,
//                                      100, 20); // Set the frame as per your requirements
//        [processing setText:@"Processing..."];
//        [backView addSubview:processing];
//
//
//
//        LOTAnimationView *animationView = [LOTAnimationView animationNamed:@"Processing"];                  //MARK: QA Fixes
//        animationView.frame = CGRectMake((LikedProductImgView.frame.size.width/2)-35,(LikedProductImgView.frame.size.height/2)-45, 70, 70); // Set the frame as per your requirements
//        animationView.loopAnimation = YES; // Set to YES if you want the animation to loop
//        [backView addSubview:animationView];
//   //     [animationView play];
        
//        if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
//            NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]);
//            if ([[[mylistingArray objectAtIndex:indexrow]objectForKey:@"stream_status"]isEqualToString:@"1"]){
//                [backView setHidden:YES];
//                [animationView stop];
//            }else{
//                [backView setHidden:NO];
//                [animationView play];
//            }
//        }
//
        
        
        UIButton * LikedProductBtntwo = [[UIButton alloc] init];
        [LikedProductBtntwo setFrame:CGRectMake((contentview.frame.size.width/2),0,contentview.frame.size.width/2,150)];
        if(([mylistingArray count]/2)+([mylistingArray count]%2)-1==indexPath.row){
            if([mylistingArray count]%2==0){                                                            //MARK: QA Fixes
                if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){
                    NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]];
                    [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@""]];
                }else{
                    if([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){        //MARK: QA Fixes
                        [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                        
                    }else{
                        [LikedProductImgViewOne setImage:[UIImage imageNamed:@"defaultuser"]];
                    }
                }
                [LikedProductBtntwo setTag:indexrow+1];
                [LikedProductBtntwo addTarget:self action:@selector(selectedproduct:) forControlEvents:UIControlEventTouchUpInside];
                
                [contentview addSubview:LikedProductImgViewOne];
                [contentview addSubview:LikedProductBtntwo];
                
                if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
                    UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                    [playIconView setFrame:CGRectMake((LikedProductImgView.frame.size.width/2) -20,(LikedProductImgView.frame.size.height/2)-20, 40, 40)];
                    [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                    [LikedProductImgViewOne addSubview:playIconView];
                    
                    UIView * backView = [[[UIView alloc]init]autorelease];
                    [backView setFrame:CGRectMake(0,0,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
                    [backView setBackgroundColor:[UIColor clearColor]];
                    [backView setHidden:YES];
                    [LikedProductImgViewOne addSubview:backView];
            
                    UILabel * processing = [[[UILabel alloc]init]autorelease];
                    processing.frame = CGRectMake((LikedProductImgViewOne.frame.size.width/2)-45,(LikedProductImgViewOne.frame.size.height/2)+20,
                                                  100, 20); // Set the frame as per your requirements
                    [processing setText:@"Processing..."];
                    [backView addSubview:processing];
            
            
            
                    LOTAnimationView *animationView = [LOTAnimationView animationNamed:@"Processing"];                  //MARK: QA Fixes
                    animationView.frame = CGRectMake((LikedProductImgViewOne.frame.size.width/2)-35,(LikedProductImgViewOne.frame.size.height/2)-45, 70, 70); // Set the frame as per your requirements
                    animationView.loopAnimation = YES; // Set to YES if you want the animation to loop
                    [backView addSubview:animationView];
                    [animationView play];
                    
                        NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]);
                        if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]isEqualToString:@"1"]){
                            [backView setHidden:YES];
                            [animationView stop];
                        }else{
                            [backView setHidden:NO];
                            [animationView play];
                        }
                }
//                if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
//                    NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]);
//                    if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]isEqualToString:@"1"]){
//                        [backView setHidden:YES];
//                        [animationView stop];
//                    }else{
//                        [backView setHidden:NO];
//                        [animationView play];
//                    }
//                }
                
                UILabel * productType = [[UILabel alloc] init];
                [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
                [productType setTextColor:whitecolor];
                [productType setBackgroundColor:clearcolor];
                [productType setTextAlignment:NSTextAlignmentCenter];
                productType.layer.cornerRadius=2;
                productType.layer.masksToBounds=YES;
                productType.numberOfLines=2;
                if([[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                    if(![[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                        [productType setText:[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
                        if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                            [productType setText:[NSString stringWithFormat:@"\n%@",[delegate.languageDict objectForKey:@"urgent"]]];
                            [productType setBackgroundColor:redcolor];
                        }else if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                            [productType setBackgroundColor:NameColor];
                        }
                        
                    }else{
                        [productType setText:@""];
                        [productType setBackgroundColor:clearcolor];
                        
                    }
                }else{
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
                    [productType setBackgroundColor:soldOutColor];
                    
                }
                [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
                [contentview addSubview:productType];
            }
        }else{
            if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
                NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]];
                [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@""]];
            }else{
                if([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){
                    [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                }else{
                    [LikedProductImgViewOne setImage:[UIImage imageNamed:@"defaultuser"]];
                }
            }
//            if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
//                NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]);
//                if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]isEqualToString:@"1"]){
//                    [backView setHidden:YES];
//                    [animationView stop];
//                }else{
//                    [backView setHidden:NO];
//                    [animationView play];
//                }
//            }
            [LikedProductBtntwo setTag:indexrow+1];
            [LikedProductBtntwo addTarget:self action:@selector(selectedproduct:) forControlEvents:UIControlEventTouchUpInside];
            [contentview addSubview:LikedProductImgViewOne];
            [contentview addSubview:LikedProductBtntwo];
            
            if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
                UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
                [playIconView setFrame:CGRectMake((LikedProductImgViewOne.frame.size.width/2) -20,(LikedProductImgViewOne.frame.size.height/2)-20, 40, 40)];
                [playIconView setImage:[UIImage imageNamed:@"product_play"]];
                [LikedProductImgViewOne addSubview:playIconView];
                
                UIView * backView = [[[UIView alloc]init]autorelease];
                [backView setFrame:CGRectMake(0,0,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
                [backView setBackgroundColor:[UIColor clearColor]];
                [backView setHidden:YES];
                [LikedProductImgViewOne addSubview:backView];
                
                UILabel * processing = [[[UILabel alloc]init]autorelease];
                processing.frame = CGRectMake((LikedProductImgViewOne.frame.size.width/2)-45,(LikedProductImgViewOne.frame.size.height/2)+20,
                                              100, 20); // Set the frame as per your requirements
                [processing setText:@"Processing..."];
                [backView addSubview:processing];
                
                
                
                LOTAnimationView *animationView = [LOTAnimationView animationNamed:@"Processing"];                  //MARK: QA Fixes
                animationView.frame = CGRectMake((LikedProductImgViewOne.frame.size.width/2)-35,(LikedProductImgViewOne.frame.size.height/2)-45, 70, 70); // Set the frame as per your requirements
                animationView.loopAnimation = YES; // Set to YES if you want the animation to loop
                [backView addSubview:animationView];
                [animationView play];
                
                NSLog(@"stream_status: %@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]);
                if ([[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"stream_status"]isEqualToString:@"1"]){
                    [backView setHidden:YES];
                    [animationView stop];
                }else{
                    [backView setHidden:NO];
                    [animationView play];
                }
            }
            UILabel * productType = [[UILabel alloc] init];
            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
            [productType setTextColor:whitecolor];
            [productType setBackgroundColor:clearcolor];
            [productType setTextAlignment:NSTextAlignmentCenter];
            productType.layer.cornerRadius=2;
            productType.layer.masksToBounds=YES;
            productType.numberOfLines=2;
            if([[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                if(![[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                    [productType setText:[NSString stringWithFormat:@"%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
                    if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                        [productType setBackgroundColor:redcolor];
                    }else if([[NSString stringWithFormat:@"\n%@",[[mylistingArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                        [productType setBackgroundColor:NameColor];
                    }
                }else{
                    [productType setText:@""];
                    [productType setBackgroundColor:clearcolor];
                }
            }else{
                [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
                [productType setBackgroundColor:soldOutColor];
            }
            [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
            [contentview addSubview:productType];
        }
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [productType setTransform:CGAffineTransformMakeScale(-1, 1)];
            [LikedProductImgViewOne setTransform:CGAffineTransformMakeScale(-1, 1)];
        }
        
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
        [_multiColorLoader stopAnimation];
        //[loadingErrorViewBG stopan];
        
    }
    @catch (NSException *exception) {
    } @finally {
    }
   // [self stopLoading];
    
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma mark - scroll
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
//    NSLog(@"scrollView.contentOffset.y:%f",scrollView.contentOffset.y);
    if (scrollView.contentOffset.y < -60 && ![refreshControl isRefreshing]) {
        [refreshControl beginRefreshing];
        if(pulltoRefresh){
        [self refreshTable];
        }
    }
}
#pragma  mark - select Product

-(void) selectedproduct:(id) sender
{
//    if (!isOpenEnabled) {
//    isOpenEnabled = true;
    int tag = (int)[sender tag];
    int viewCount =[[[mylistingArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[mylistingArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[mylistingArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [mylistingArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
        }
    }
    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];

    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:mylistingArray selectedIndex:(int)[sender tag]];
    NSLog(@"PRODUCT_ID: %@",[[mylistingArray objectAtIndex:tag]objectForKey:@"post_type"]);
    itemDetailPageObj.product_Id = [[mylistingArray objectAtIndex:tag]objectForKey:@"id"];
            itemDetailPageObj.product_Id = [[mylistingArray objectAtIndex:tag]objectForKey:@"id"];
            itemDetailPageObj.stream_url = [[mylistingArray objectAtIndex:tag]objectForKey:@"stream_thumbnail"];
            itemDetailPageObj.seller_Id = [[mylistingArray objectAtIndex:tag]objectForKey:@"seller_id"];
            itemDetailPageObj.video_id = [[mylistingArray objectAtIndex:tag]objectForKey:@"video_id"];
            itemDetailPageObj.product_Id = [[mylistingArray objectAtIndex:tag]objectForKey:@"id"];
    if ([[[mylistingArray objectAtIndex:tag]objectForKey:@"stream_thumbnail"]isEqualToString:@""]){
        itemDetailPageObj.videoPage = @"false";
    }else{
        itemDetailPageObj.videoPage = @"true";
    }
        [vc pushViewController:itemDetailPageObj animated:YES];
        [itemDetailPageObj release];
    
//    }
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [listProductTableView release];
    [super dealloc];
}

@end
