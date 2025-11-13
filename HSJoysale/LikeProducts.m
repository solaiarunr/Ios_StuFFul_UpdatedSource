//
//  LikeProducts.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Like shows particular users Liked product, It may b own product or other user products
 * profile page> My listing Tab
 */

#import "LikeProducts.h"
#import "ItemDetailPage.h"

@interface LikeProducts ()

@end

@implementation LikeProducts

#pragma mark - View Load
- (void)viewDidLoad {
    
    //initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    likeProductsArray = [[NSMutableArray alloc] init];
    
    

    //Appearance
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-165)];
    MainView.layer.masksToBounds=YES;

    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    [likedProductTableView reloadData];
    [likedProductTableView setBackgroundColor:BackGroundColor];
    likedProductTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    likedProductTableView.separatorColor = [UIColor clearColor];
    if (is_iPhoneX) {
        [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-220)];
    }else{
        [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-185)];
    }
    likedProductTableView.alwaysBounceVertical = YES;

    refreshControl = [[UIRefreshControl alloc] init];
    refreshControl.tintColor = [UIColor grayColor];
    [likedProductTableView addSubview:refreshControl];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    
    tempUserId = [delegate.userIDArray objectAtIndex:0];

    //FunctionCall
    [self noItemFindFunction];
    [self performSelectorOnMainThread:@selector(loadingIndicator) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(loadingLikedData) withObject:nil waitUntilDone:NO];
    [super viewDidLoad];
}

#pragma mark View Will Appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    [self setNeedsStatusBarAppearanceUpdate];

    //Appearance
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];
    [likedProductTableView reloadData];
    pulltoRefresh = YES;
    [super viewWillAppear:animated];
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [likedProductTableView addSubview:loadingErrorViewBG];

}


#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([likeProductsArray count]==0)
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
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, 50, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoadig
{
    [likedProductTableView setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [likedProductTableView setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}



#pragma mark - CallingApiModal
-(void) loadingLikedData
{
        
        [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:@"0" limit:@"20" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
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
#pragma mark - PullDown Refresh
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([likeProductsArray count]%20==0 && [likeProductsArray count]>=20){

    [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:[NSString stringWithFormat:@"%d",(int)[likeProductsArray count]] limit:@"20" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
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
    
//    [likedProductTableView reloadData];
    [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:@"0" limit:@"20" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    [self checkIfhavsData];

}

#pragma mark - CallingApiModal

-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString *)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=nil)
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&seller_id=%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type,tempUserId];
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=&item_id=%@&seller_id%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&seller_id=%@",restAuth,type,price,search_key,category_id,subcategory_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type,tempUserId];
        }
        
        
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
                if ([offset  isEqual: @"0"]) {
                    [likeProductsArray removeAllObjects];
                }
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                [defaultDict addEntriesFromDictionary:responseDictionary];
                [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:defaultDict type:@""]];
                
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                
                if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"])
                {
                    [likeProductsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                
                if([likeProductsArray count]%20==0 && [likeProductsArray count]>=20){
                    // Add infinite scroll handler
                    typeof(self) weakSelf = self;
                    [likedProductTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                        [weakSelf bottomrefreshTable:^{
                            // Finish infinite scroll animations
                        }];
                    }];
                    
                }
                
                    dispatch_async(dispatch_get_main_queue(), ^{
                pulltoRefresh = YES;
                [likedProductTableView reloadData];
                [self checkIfhavsData];
                [refreshControl endRefreshing];
                [likedProductTableView finishInfiniteScroll];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{

                    pulltoRefresh = YES;
                    [self checkIfhavsData];
                    [refreshControl endRefreshing];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
//                    [self refreshTable];
                    });

                }
            }
        }];
        [dataTask resume];
}


#pragma mark - UITable datasource and delegate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row!=([likeProductsArray count]/2)+([likeProductsArray count]%2)){
        return (delegate.windowWidth/2)-5;
    }else{
        return (delegate.windowWidth/2)+5;
    }
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return ([likeProductsArray count] + 1) / 2; // Ceiling division for two items per row
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
    }

    // Clear previous content views
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];

    int indexRow = (int)indexPath.row * 2;
    
    for (int i = 0; i < 2; i++) {
        if (indexRow + i >= [likeProductsArray count]) break; // Skip if no item for the right column

        // Get product data and create main content view
        NSDictionary *product = likeProductsArray[indexRow + i];
        CGFloat xOffset = i * (delegate.windowWidth / 2);
        UIView *contentView = [[UIView alloc] initWithFrame:CGRectMake(xOffset, 0, delegate.windowWidth / 2, delegate.windowWidth / 2 - 5)];
        contentView.backgroundColor = BackGroundColor;
        contentView.layer.masksToBounds = YES;
        
        // Image View
        UIImageView *productImageView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, contentView.frame.size.width - 20, contentView.frame.size.width - 20)];
        productImageView.contentMode = UIViewContentModeScaleAspectFill;
        productImageView.layer.cornerRadius = 5.0f;
        productImageView.clipsToBounds = YES;
        [contentView addSubview:productImageView];
        
        // Load image based on post type
        NSString *imageUrl = nil;
        if ([product[@"post_type"] isEqualToString:@"video"]) {
            imageUrl = product[@"stream_thumbnail"];
            UIImageView *playIconView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"product_play"]];
            playIconView.frame = CGRectMake((productImageView.frame.size.width - 40) / 2, (productImageView.frame.size.height - 40) / 2, 40, 40);
            [productImageView addSubview:playIconView];
        } else if ([product[@"photos"] count] > 0) {
            imageUrl = product[@"photos"][0][@"item_url_main_350"];
        }
        
        if (imageUrl) {
            [productImageView sd_setImageWithURL:[NSURL URLWithString:imageUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        } else {
            productImageView.image = [UIImage imageNamed:@"defaultuser"];
        }
        
        // Button for tap action
        UIButton *productButton = [UIButton buttonWithType:UIButtonTypeCustom];
        productButton.frame = contentView.bounds;
        productButton.tag = indexRow + i;
        [productButton addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
        [contentView addSubview:productButton];
        
        // Product Type Label
        UILabel *productTypeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        productTypeLabel.font = [UIFont fontWithName:appFontRegular size:12];
        productTypeLabel.textColor = whitecolor;
        productTypeLabel.textAlignment = NSTextAlignmentCenter;
        productTypeLabel.layer.cornerRadius = 2;
        productTypeLabel.layer.masksToBounds = YES;
        productTypeLabel.numberOfLines = 2;
        
        // Set promotion text and color
        if ([product[@"item_status"] isEqualToString:@"onsale"] && delegate.promotionModuleFlag) {
//            NSString *promotionType = product[@"promotion_type"];
//            productTypeLabel.text = [promotionType isEqualToString:@""] ? @"" : promotionType;
            [productTypeLabel setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexRow + i]objectForKey:@"promotion_type"]]];
            if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexRow + i]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                [productTypeLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                [productTypeLabel setBackgroundColor:redcolor];
            }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexRow + i]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                [productTypeLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                [productTypeLabel setBackgroundColor:NameColor];
            }else{
                [productTypeLabel setText:@""];
                [productTypeLabel setBackgroundColor:clearcolor];

            }
//            productTypeLabel.backgroundColor = [promotionType isEqualToString:@"Urgent"] ? redcolor : clearcolor;
//            productTypeLabel.backgroundColor = [promotionType isEqualToString:@"ad"] ? NameColor : clearcolor;

        } else {
            productTypeLabel.text = [delegate.languageDict objectForKey:@"sold"];
            productTypeLabel.backgroundColor = soldOutColor;
        }
        
        // Adjust frame to fit text
        [productTypeLabel sizeToFit];
        CGRect typeLabelFrame = productTypeLabel.frame;
        typeLabelFrame.origin.x = productImageView.frame.size.width - typeLabelFrame.size.width - 15;
        typeLabelFrame.origin.y = 10;
        typeLabelFrame.size.width += 10;
        typeLabelFrame.size.height = 30;
        productTypeLabel.frame = typeLabelFrame;
        [contentView addSubview:productTypeLabel];
        
        // Add RTL adjustment for Arabic language
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            productImageView.transform = CGAffineTransformMakeScale(-1, 1);
            productTypeLabel.transform = CGAffineTransformMakeScale(-1, 1);
        }
        
        // Add to cell's content view
        [cell.contentView addSubview:contentView];
    }

    return cell;
}

//-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
//    return ([likeProductsArray count]/2)+([likeProductsArray count]%2);
//}

//UITableViewCell

//-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
//{
//    static NSString *identifier = @"Cell";
//    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
//    
//    if (cell == nil)
//    {
//        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
//    }
//    
//    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
//    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
//
//    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
//    [cell.contentView setBackgroundColor:[UIColor clearColor]];
//    [cell setBackgroundColor:[UIColor clearColor]];
//    @try {
//        int indexrow = (int) indexPath.row * 2;
//        
//        UIView * contentview = [[[UIView alloc]init]autorelease];
//        [contentview setBackgroundColor:BackGroundColor];
//        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,((delegate.windowWidth/2))-5)];
//        contentview.layer.masksToBounds=YES;
//        
//        UIImageView * LikedProductImgView = [[[UIImageView alloc]init]autorelease];
//        [LikedProductImgView setFrame:CGRectMake(10,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
//        [LikedProductImgView setBackgroundColor:[UIColor clearColor]];
//        LikedProductImgView.layer.borderWidth = 0;
//        LikedProductImgView.layer.borderColor = AdvanceSearchPageColor.CGColor;
//        [LikedProductImgView setUserInteractionEnabled:YES];
//        [LikedProductImgView setContentMode:UIViewContentModeScaleAspectFill];
//        LikedProductImgView.layer.masksToBounds=YES;
//        LikedProductImgView.layer.cornerRadius = 5.0f;
//        LikedProductImgView.clipsToBounds = YES;
//        if ([[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
//            NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[likeProductsArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"]];
//            NSLog(@"THUMBUR:%@",thumbUrl);
//            [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//        }else{
//            if([[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"photos"] count]>0){
//               [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//               
//           }else{
//               [LikedProductImgView setImage:[UIImage imageNamed:@"defaultuser"]];
//           }
//        }
//        [contentview addSubview:LikedProductImgView];
//        if ([[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
//            UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
//            [playIconView setFrame:CGRectMake((LikedProductImgView.frame.size.width/2) -20,(LikedProductImgView.frame.size.height/2)-20, 40, 40)];
//            [playIconView setImage:[UIImage imageNamed:@"product_play"]];
//            [LikedProductImgView addSubview:playIconView];
//        }
//        UIButton * LikedProductBtnOne = [UIButton buttonWithType:UIButtonTypeCustom];
//        [LikedProductBtnOne setFrame:CGRectMake(0,0,contentview.frame.size.width/2,150)];
//        [LikedProductBtnOne addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
//        [LikedProductBtnOne setTag:(int)indexrow];
//        [contentview addSubview:LikedProductBtnOne];
//        
//        
//        UILabel * productType = [[UILabel alloc] init];
//        [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
//        [productType setTextColor:whitecolor];
//        [productType setBackgroundColor:clearcolor];
//        [productType setTextAlignment:NSTextAlignmentCenter];
//        productType.layer.cornerRadius=2;
//        productType.layer.masksToBounds=YES;
//        productType.numberOfLines=2;
//        if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
//            if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
//                [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]]];
//                if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
//                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
//                    [productType setBackgroundColor:redcolor];
//                }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
//                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
//                    [productType setBackgroundColor:NameColor];
//                }
//                
//            }else{
//                [productType setText:@""];
//                [productType setBackgroundColor:clearcolor];
//                
//            }
//        }else{
//            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
//            [productType setBackgroundColor:soldOutColor];
//            
//        }
//        [productType setFrame:CGRectMake(LikedProductImgView.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
//        [contentview addSubview:productType];
//        
//        
//        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
//            [LikedProductImgView setTransform:CGAffineTransformMakeScale(-1, 1)];
//        }
//        
//        UIImageView * LikedProductImgViewOne = [[[UIImageView alloc]init]autorelease];
//        [LikedProductImgViewOne setFrame:CGRectMake(((contentview.frame.size.width/2))+5,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
//        [LikedProductImgViewOne setBackgroundColor:[UIColor clearColor]];
//        LikedProductImgViewOne.layer.borderWidth = 0;
//        LikedProductImgViewOne.layer.borderColor = AdvanceSearchPageColor.CGColor;
//        [LikedProductImgViewOne setUserInteractionEnabled:YES];
//        [LikedProductImgViewOne setContentMode:UIViewContentModeScaleAspectFill];
//        LikedProductImgViewOne.layer.masksToBounds=YES;
//        LikedProductImgViewOne.layer.cornerRadius = 5.0f;
//        LikedProductImgViewOne.clipsToBounds = YES;
//        
//        UIButton * LikedProductBtntwo = [[UIButton alloc] init];
//        [LikedProductBtntwo setFrame:CGRectMake((contentview.frame.size.width/2),0,contentview.frame.size.width/2,150)];
//        if(([likeProductsArray count]/2)+([likeProductsArray count]%2)-1==indexPath.row){
//            if([likeProductsArray count]%2==0){
//                if ([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){
//                    NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]];
//                    [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                    [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                    NSLog(@"THUMBUR:%@",thumbUrl);
//                }else{
//                    if([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){
//                        [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                        
//                    }else{
//                        [LikedProductImgViewOne setImage:[UIImage imageNamed:@"defaultuser"]];
//                    }
//                }
//                if ([[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"post_type"]isEqualToString:@"video"]){
//                    UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
//                    [playIconView setFrame:CGRectMake((LikedProductImgView.frame.size.width/2) -20,(LikedProductImgView.frame.size.height/2)-20, 40, 40)];
//                    [playIconView setImage:[UIImage imageNamed:@"product_play"]];
//                    [LikedProductImgViewOne addSubview:playIconView];
//                }
//                [LikedProductBtntwo setTag:indexrow+1];
//                [LikedProductBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
//                
//                [contentview addSubview:LikedProductImgViewOne];
//                [contentview addSubview:LikedProductBtntwo];
//                
//                
//                UILabel * productType = [[UILabel alloc] init];
//                [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
//                [productType setTextColor:whitecolor];
//                [productType setBackgroundColor:clearcolor];
//                [productType setTextAlignment:NSTextAlignmentCenter];
//                productType.layer.cornerRadius=2;
//                productType.layer.masksToBounds=YES;
//                productType.numberOfLines=2;
//                if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
//                    if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
//                        [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
//                        if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
//                            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
//                            [productType setBackgroundColor:redcolor];
//                        }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
//                            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
//                            [productType setBackgroundColor:NameColor];
//                        }
//                        
//                    }else{
//                        [productType setText:@""];
//                        [productType setBackgroundColor:clearcolor];
//                        
//                    }
//                }else{
//                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
//                    [productType setBackgroundColor:soldOutColor];
//                    
//                }
//                [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
//                [contentview addSubview:productType];
//                
//            }else{
//            }
//        }else{
//            if ([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){
//                NSString *thumbUrl = [NSString stringWithFormat:@"%@", [[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]];
//                [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                NSLog(@"THUMBUR:%@",thumbUrl);
//            }else{
//                if([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){
//                    [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                    
//                }else{
//                    [LikedProductImgViewOne setImage:[UIImage imageNamed:@"defaultuser"]];
//                }
//            }
//            [LikedProductBtntwo setTag:indexrow+1];
//            [LikedProductBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
//            [contentview addSubview:LikedProductImgViewOne];
//            [contentview addSubview:LikedProductBtntwo];
//            
//            if ([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"post_type"]isEqualToString:@"video"]){//MARK: QA Fixes
//                UIImageView * playIconView = [[[UIImageView alloc]init]autorelease];
//                [playIconView setFrame:CGRectMake((LikedProductImgView.frame.size.width/2) -20,(LikedProductImgView.frame.size.height/2)-20, 40, 40)];
//                [playIconView setImage:[UIImage imageNamed:@"product_play"]];
//                [LikedProductImgViewOne addSubview:playIconView];
//            }
//            
//            UILabel * productType = [[UILabel alloc] init];
//            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
//            [productType setTextColor:whitecolor];
//            [productType setBackgroundColor:clearcolor];
//            [productType setTextAlignment:NSTextAlignmentCenter];
//            productType.layer.cornerRadius=2;
//            productType.layer.masksToBounds=YES;
//            productType.numberOfLines=2;
//            if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
//                if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
//                    [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
//                    if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
//                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
//                        [productType setBackgroundColor:redcolor];
//                    }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
//                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
//                        [productType setBackgroundColor:NameColor];
//                    }
//                    
//                }else{
//                    [productType setText:@""];
//                    [productType setBackgroundColor:clearcolor];
//                    
//                }
//            }else{
//                [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
//                [productType setBackgroundColor:soldOutColor];
//                
//            }
//            [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
//            [contentview addSubview:productType];
//        }
//        
//        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
//            [productType setTransform:CGAffineTransformMakeScale(-1, 1)];
//            [LikedProductImgView setTransform:CGAffineTransformMakeScale(-1, 1)];
//        }
//        [cell.contentView addSubview:contentview];
//        [cell.contentView setBackgroundColor:[UIColor clearColor]];
//        [cell setBackgroundColor:[UIColor clearColor]];
//        
//    }
//    
//    @catch (NSException *exception) {
//    } @finally {
//        
//    }
//    return cell;
//}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma  mark - select Product

-(void) selectedExchange:(id) sender
{
    int tag = (int)[sender tag];
    int viewCount =[[[likeProductsArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[likeProductsArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[likeProductsArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [likeProductsArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
        }
    }
    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:likeProductsArray selectedIndex:(int)[sender tag]];
    NSLog(@"PRODUCT_ID: %@",[[likeProductsArray objectAtIndex:tag]objectForKey:@"post_type"]);
    itemDetailPageObj.product_Id = [[likeProductsArray objectAtIndex:tag]objectForKey:@"id"];
    if ([[[likeProductsArray objectAtIndex:tag]objectForKey:@"post_type"]isEqualToString:@"video"]){
        itemDetailPageObj.videoPage= @"true";
        
        itemDetailPageObj.itemPage = @"true";
                itemDetailPageObj.product_Id = [[likeProductsArray objectAtIndex:tag]objectForKey:@"id"];
                itemDetailPageObj.stream_url = [[likeProductsArray objectAtIndex:tag]objectForKey:@"stream_thumbnail"];
                itemDetailPageObj.seller_Id = [[likeProductsArray objectAtIndex:tag]objectForKey:@"seller_id"];
                itemDetailPageObj.video_id = [[likeProductsArray objectAtIndex:tag]objectForKey:@"video_id"];
        itemDetailPageObj.refreshInfo = ^(BOOL shouldRefresh) {
            if (shouldRefresh) {
                // Code to refresh information
                NSLog(@"Refreshing information");
            } else {
                NSLog(@"Not refreshing information");
            }
        };
        itemDetailPageObj.product_Id = [[likeProductsArray objectAtIndex:tag]objectForKey:@"id"];
    }
    
    [vc pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
}




#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [likedProductTableView release];
    [super dealloc];
}

@end
