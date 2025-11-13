
//
//  HomePage.m
//  HSJoysale
//
//  Created by BTMANI on 01/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "HomePage.h"
#import "AppDelegate.h"
#import "DefensiveClass.h"
#import "Reachability.h"
#import "ItemDetailPage.h"
#import "AdvanceSearchPage.h"
#import "CommentPage.h"
#import "SearchResult.h"
#import "welcomeScreen.h"
#import "NotificationPage.h"
#import "CHTCollectionViewWaterfallCell.h"
#import "CHTCollectionViewWaterfallHeader.h"
#import "CHTCollectionViewWaterfallFooter.h"
#import "SBJson.h"
#import "NSString+FontAwesome.h"
#import "UIImage+FontAwesome.h"
#import "NSDate+DateMath.h"
#import "subCategoryPage.h"
#import "PickLocation.h"
#import "StoryAllViewController.h"
#import "NewvideoTableViewCell.h"

#define CELL_Newvideo @"NewvideoTableViewCell"
#define CELL_IDENTIFIER @"WaterfallCell"
#define HEADER_IDENTIFIER @"WaterfallHeader"
#define FOOTER_IDENTIFIER @"WaterfallFooter"

@interface HomePage ()<locationDelegate>

//for CollectionViewCell
@property (nonatomic, strong) NSMutableArray *cellSizes;
@property (nonatomic) CGRect originalFrame;

/**
 To identify the reachability of the network
 */
@property (nonatomic) Reachability *hostReachability;
@property (nonatomic) Reachability *internetReachability;
@property (nonatomic) Reachability *wifiReachability;

@end

@implementation HomePage

//CollectionView to Show Datas
@synthesize collectionView;
@synthesize bannerView1;
@synthesize videoid;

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
    NoMoreItem = false;
    isLocationShow = true;
    hideLocation = true;
    isCategoryAnimated = false;
    categoryreload = true;
    //obj Intialization
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:NO];
        promotionsIDs = [[NSArray alloc] init];

    [delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    filterArray = [[NSMutableArray alloc] init];
    homePageArray = [[NSMutableArray alloc]initWithCapacity:0];
    videoAddArray = [[NSMutableArray alloc]initWithCapacity:0];
    videoArray = [[NSMutableArray alloc] initWithCapacity:0];
    originalArray = [[NSMutableArray alloc]initWithCapacity:0];
    hts_videoParamsArray = [[NSMutableArray alloc]init];
    refreshControl = [[UIRefreshControl alloc]init];
    [hts_videoParamsArray addObject:@""];
    taptouch = YES;
    delegate.langchangeFlag = NO;
    [self setNeedsStatusBarAppearanceUpdate];
    [homeTableview registerClass:[NewvideoTableViewCell class] forCellReuseIdentifier:CELL_Newvideo];
    
    homePageHeaderTable = [[UITableView alloc]init] ;
    homeTableview = [[UITableView alloc]init];
    filterScroll=[[UIScrollView alloc] init];
    loadingErrorViewBG = [[UIView alloc]init];
//    NSLog(@"location:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]);
//    NSLog(@"maplocation:%@",delegate.mapLocationArray);
    //appearance and subviews
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setTranslatesAutoresizingMaskIntoConstraints:NO];
    [self.view setBackgroundColor:BackGroundColor];
    //    [self.view addSubview:homeTableview];
    [self.view addSubview:self.collectionView];
    [self.view bringSubviewToFront:homePageHeaderTable];
    //    [self.view sendSubviewToBack:homeTableview];
    [self.view sendSubviewToBack:self.collectionView];
    [self.view addSubview:homePageHeaderTable];
    //[self.view setBackgroundColor:[UIColor greenColor]];
    
    //Properties

    
    [homePageHeaderTable setScrollEnabled:NO];
    [homePageHeaderTable setDelegate:self];
    [homePageHeaderTable setDataSource:self];
    [homePageHeaderTable setBackgroundColor:clearcolor];
    [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,3,206,44)];
    [homePageHeaderTable setSeparatorColor:[UIColor clearColor]];
    homePageHeaderTable.translatesAutoresizingMaskIntoConstraints = NO;
    [homePageHeaderTable setTag:100];
    
    [homeTableview setDelegate:self];
    [homeTableview setDataSource:self];
    [homeTableview setBackgroundColor:clearcolor];
    [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285)];
    [homeTableview setSeparatorColor:[UIColor clearColor]];
    homeTableview.translatesAutoresizingMaskIntoConstraints = NO;
    [homeTableview setTag:101];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (delegate.bannerEnable) {
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285)];
//            NSLog(@"bannerenable yes");
        }else{
            [homeTableview setFrame:CGRectMake(0,52,delegate.windowWidth,90)];
//            NSLog(@"bannerenable not");
        }
    });
    
    //    loadingErrorViewBG.frame = CGRectMake(0, 100, delegate.windowWidth, delegate.windowHeight-200);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    dateFormatter=[[NSDateFormatter alloc]init];
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    //Functionalities
    
    if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:[delegate.languageDict valueForKey:@"WorldWide"]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@""];//latitude 0
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@""];//longitude 1
        [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[delegate.languageDict valueForKey:@"WorldWide"]];//longitude 1
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:@""];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:@""];
    }else if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:@"setLocation"]){
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//latitude 0
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//longitude 1
        [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//longitude 1
        
        //        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];
        //        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];
    }
    [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:NO];
    [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
    
    //Bools and initializeValue
    
    delegate.advancesearchFlag = NO;
    
    //Change the host name here to change the server you want to monitor.
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reachabilityChanged:) name:kReachabilityChangedNotification object:nil];
    NSString *remoteHostName = @"www.apple.com";
    
    self.hostReachability = [Reachability reachabilityWithHostName:remoteHostName];
    [self.hostReachability startNotifier];
    [self updateInterfaceWithReachability:self.hostReachability];
    
    self.internetReachability = [Reachability reachabilityForInternetConnection];
    [self.internetReachability startNotifier];
    [self updateInterfaceWithReachability:self.internetReachability];
    
    self.wifiReachability = [Reachability reachabilityForLocalWiFi];
    [self.wifiReachability startNotifier];
    [self updateInterfaceWithReachability:self.wifiReachability];
    
    
    refreshControl = [[UIRefreshControl alloc] init];
    refreshControl.tintColor = [UIColor grayColor];
    [self.collectionView addSubview:refreshControl];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    self.collectionView.alwaysBounceVertical = YES;
    
    [collectionView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
        [self bottomrefreshTable:^{
        }];
    }];
    
    //Functions
    [self getLocationnonvoid];
    [self barButtonItems];
    [self loadingIndicator];
    [self noItemFindFunction];
//    [self configureBannerView];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    if (delegate.currentlatitude!=0 || !delegate.isProductBeforeLoad)
    {
        [self performSelector:@selector(loadDataAfterFewSecond) withObject:nil afterDelay:0.5];
    }
    else
    {
        [self loadingHomePageData];
    }
//    NSLog(@"check initial");
    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"initial_setup_address"]==NULL) {
        NSLog(@"got initial %@",[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"]);
        if ([[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"] != NULL) {
            NSLog(@"done %@",[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"]);

            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"];
            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_lat"]floatValue];
            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_lng"]floatValue];
            //when picklocation submit act, set initial_setup_address - true, Otherwise need to show Home current location
//            [[NSUserDefaults  standardUserDefaults] setValue:@"true" forKey:@"initial_setup_address"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
//    //add
//
//    if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"distance_value"]stringValue] != NULL) {
//        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[[[NSUserDefaults standardUserDefaults] valueForKey:@"distance_value"]stringValue]];
//    }
//
//else
//{
//    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
//
//}
    
    isBannerEnable = YES;
    [self.view addSubview:self.collectionView];
    [self.view bringSubviewToFront:homePageHeaderTable];
    [self.view sendSubviewToBack:self.collectionView];
    [collectionView setHidden:NO];
    [self.collectionView reloadData];
    [collectionView reloadData];
    [homeTableview reloadData];
    [collectionView layoutIfNeeded];
    
    

}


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
    bannerView1 = [[[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 50)]autorelease];
    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
    NSString *admob = @"ca-app-pub-3940256099942544/2934735716";
    //NSLog(@"valuesssadmob:%@",admob);
    //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
    self.bannerView1.adUnitID = admob; //adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:bannerView1];
    [bannerView1 loadRequest:[GADRequest request]];
    
}

-(void)showLocationTip:(BOOL)status{
    
    
    if (status) {
        if (!isLocationShow) {
            isLocationShow = true;
            [UIView animateWithDuration:0.5 delay:0 options:UIViewAnimationOptionCurveLinear  animations:^{
                //code with animation
                if (delegate.bannerEnable) {
                    if ([homePageArray count]<4) {
                        [homePageHeaderTable setAlpha:0.0];
                    }else{
                        [homePageHeaderTable setAlpha:1.0];
                    }
                }
              
            } completion:nil];
        }
    }else{
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(7 * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [UIView animateWithDuration:0.5 delay:0 options:UIViewAnimationOptionCurveLinear  animations:^{
            //code with animation
            [homePageHeaderTable setAlpha:0.0];
        } completion:^(BOOL finished) {
            //code for completion
            isLocationShow = FALSE;
        }];
    });
    }
}
#pragma mark - image slider with automatic scroll

-(void)configureImageSlider{
    imageSlider = [[[JOLImageSlider alloc] initWithFrame:CGRectMake(0,0,delegate.windowWidth, 200) andSlides: delegate.bannerDetailsArray]autorelease];
    [imageSlider setBackgroundColor:BackGroundColor];
    imageSlider.delegate = self;
    [imageSlider setAutoSlide: YES];
    [imageSlider setPlaceholderImage:@"placeholder.png"];
    [imageSlider setContentMode: UIViewContentModeScaleAspectFill];
}



- (void)imagePager:(JOLImageSlider *)imagePager didSelectImageAtIndex:(NSUInteger)index {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:index]objectForKey:@"bannerURL"]] options:@{} completionHandler:nil];
}


-(void)bannerGestureTapped:(UIGestureRecognizer*) sender{
    int tag =(int)sender.view.tag;
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:tag]objectForKey:@"bannerURL"]] options:@{} completionHandler:nil];
}


-(void) categorysetting1{
    categoryScrollView = [UIScrollView new];
    [categoryScrollView setBackgroundColor:BackGroundColor];
    // delegate.bannerEnable = NO;
    if (delegate.bannerEnable) {
        [categoryScrollView setFrame:CGRectMake(0,155,delegate.windowWidth, 85)];
    }else{
        [categoryScrollView setFrame:CGRectMake(0,0,delegate.windowWidth, 85)];
    }
    
    //[categoryScrollView setPagingEnabled:YES];
    [categoryScrollView setContentSize:CGSizeMake([[delegate.getcategoryDict objectForKey:@"category"]count]*101, 0)];
    categoryScrollView.userInteractionEnabled = YES;
    
    [categoryScrollView setScrollEnabled:YES];
    [categoryScrollView setShowsVerticalScrollIndicator:NO];
    categoryScrollView.showsHorizontalScrollIndicator=NO;
    
    for(int i = 0; i < [[delegate.getcategoryDict objectForKey:@"category"] count]; i++)
    {
        UIImageView *imageView = [[UIImageView alloc] init];  // Use alloc-init instead of new
        [imageView setFrame:CGRectMake((i * 100) + 25, 10, 50, 50)];
        
        NSString *cat_imgstr = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:i] objectForKey:@"category_img"]];
        cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
        
        // Set image using SDWebImage
        [imageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        
        imageView.layer.cornerRadius = 25;
        imageView.layer.masksToBounds = YES;
        [imageView setContentMode:UIViewContentModeScaleAspectFit];
        [imageView setUserInteractionEnabled:YES];
        [imageView setTag:i];
        
        [categoryScrollView addSubview:imageView];
        [imageView release];  // Explicitly release the imageView to avoid memory leaks

        // Set up the label
        UILabel *contentLable = [[UILabel alloc] init];
        [contentLable setFrame:CGRectMake((i * 100) + 10, imageView.frame.origin.y + imageView.frame.size.height, 80, 30)];
        [contentLable setBackgroundColor:[UIColor clearColor]];
        [contentLable setFont:[UIFont fontWithName:appFontRegular size:15]];
        [contentLable setText:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:i] objectForKey:@"category_name"]];
        [contentLable setTextColor:headercolor];
        [contentLable setTextAlignment:NSTextAlignmentCenter];
        [contentLable setNumberOfLines:2];
        
        [categoryScrollView addSubview:contentLable];
        [contentLable release];  // Release contentLabel to avoid memory leaks

        // Add gesture recognizer to imageView
        UITapGestureRecognizer *imageTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotocategorypage:)];
        [imageView addGestureRecognizer:imageTap];
        [imageTap release];  // Release gesture recognizer
    }

    
}
- (void)cellContentViewTapped:(UITapGestureRecognizer *)gesture {
    NSInteger row = gesture.view.tag;
    //NSLog(@"Content view tapped! Row: %ld", (long)row);
    delegate.advancesearchFlag = YES;
    [delegate.filterSubcategoryDic addEntriesFromDictionary:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row]];
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row] objectForKey:@"category_id"]];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row] objectForKey:@"category_name"]];
    if ([[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row]objectForKey:@"subcategory"] count]==0) {
        [self arrangeFilterArray:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row]objectForKey:@"filters"]];
    }else{
        subCategoryPage * pageObj = [[subCategoryPage alloc]initWithNibName:@"subCategoryPage" bundle:nil];
        [pageObj setCategoryDict:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:row]];
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
    }
}
- (void)didSelectItemAtIndex:(NSInteger)index {
    //NSLog(@"Item selected at index: %ld", (long)index);
    // Call your desired function here
    delegate.advancesearchFlag = YES;
    [delegate.filterSubcategoryDic addEntriesFromDictionary:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index]];
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index] objectForKey:@"category_id"]];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index] objectForKey:@"category_name"]];
    if ([[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index]objectForKey:@"subcategory"] count]==0) {
        [self arrangeFilterArray:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index]objectForKey:@"filters"]];
    }else{
        subCategoryPage * pageObj = [[subCategoryPage alloc]initWithNibName:@"subCategoryPage" bundle:nil];
        [pageObj setCategoryDict:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:index]];
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
    }
}
-(void)gotocategorypage:(UIGestureRecognizer*) sender
{
    int tag =(int)sender.view.tag;
    
    delegate.advancesearchFlag = YES;
    [delegate.filterSubcategoryDic addEntriesFromDictionary:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_id"]];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_name"]];
    if ([[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"subcategory"] count]==0) {
        [self arrangeFilterArray:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"filters"]];
    }else{
        subCategoryPage * pageObj = [[subCategoryPage alloc]initWithNibName:@"subCategoryPage" bundle:nil];
        [pageObj setCategoryDict:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
    }



    
}

#pragma mark - viewWillAppear

-(void) viewWillAppear:(BOOL)animated{

    taptouch = YES;
    NoMoreItem = FALSE;
    
    [self setNeedsStatusBarAppearanceUpdate];
    [delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:NO];
    
    //Appearance
        dispatch_async(dispatch_get_main_queue(), ^{
    [self.navigationController setNavigationBarHidden:NO];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
     [self.navigationController.navigationBar setBottomBorderColor:[UIColor redColor] height:3];

    //    [delegate adminchecking];
  //  [collectionView reloadData];
        [collectionView reloadData];
        [collectionView layoutIfNeeded];
    });
    
    //functionality
    [searchbarBtn setEnabled:YES];
    count=0;
    
    CGPoint offset = collectionView.contentOffset;
    
    @try
    {
        if (delegate.favHomeFlag)
        {
            if ([homePageArray count]==[delegate.detailPageArray count])
            {
                delegate.favHomeFlag = NO;
                [homePageArray removeAllObjects];
                [originalArray removeAllObjects];
                [videoArray removeAllObjects];
                [collectionView reloadData];
                [collectionView layoutIfNeeded];
                [homePageArray addObjectsFromArray:delegate.detailPageArray];
            }
        }
        if([originalArray count]!=0)
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [collectionView reloadData];
                [collectionView layoutIfNeeded];
                [collectionView layoutIfNeeded];// Force layout so things are updated before resetting the contentOffset.
                [collectionView setContentOffset:offset];
            });
        }
        

        if(delegate.advancesearchFlag || [delegate.deleteProduct isEqualToString:@"YES"] || [delegate.promoteProduct isEqualToString:@"YES"])
        {
            delegate.advancesearchFlag = NO;
            delegate.deleteProduct=@"";
            delegate.promoteProduct =@"";
            [self filterscroll];
            [self searchDatasparsing];
        }
        if (delegate.langchangeFlag == YES) {

            [self loadingHomePageData];
        }
        

        [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
    }
    @catch (NSException * e) {
        //NSLog(@"Exception: %@", e);
    }
    //NSLog(@"location:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]);
    //NSLog(@"maplocation:%@",delegate.mapLocationArray);
    [self noItemFindFunction];
    
    

    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:@"appfirsttime"]){
        [UIApplication sharedApplication].statusBarHidden = YES;
    }else{
        [UIApplication sharedApplication].statusBarHidden = NO;
    }

    
    
    if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"page_redirection"] isEqualToString:@"notification"]){
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"page_redirection"];
        NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
        [self.navigationController pushViewController:NotificationPageObj animated:YES];
        [NotificationPageObj release];
    }else if([[[NSUserDefaults standardUserDefaults] valueForKey:@"page_redirection"] isEqualToString:@"message"]){
        [self.tabViewControllerObj.tabBarController selectTab:3];
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"page_redirection"];
    }
 
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    [self showAndHideHomePageHeaderTable];
    NSIndexSet *indexSet = [NSIndexSet indexSetWithIndex:1];
    [homeTableview reloadSections:indexSet withRowAnimation:UITableViewRowAnimationAutomatic];
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.frame = self.navigationController.navigationBar.bounds;
    gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor,
                              (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor ];
    gradientLayer.startPoint = CGPointMake(0.0, 0.5);
    gradientLayer.endPoint = CGPointMake(1.0, 0.5);
    UIGraphicsBeginImageContext(gradientLayer.bounds.size);
    [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
    UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
//         [self.navigationController.navigationBar setBottomBorderColor:[UIColor redColor] height:0.7];
    [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];
    
    UIColor *color = [UIColor blackColor];
    self.navigationController.navigationBar.barTintColor = color;
    
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:@"appfirsttime"]){
        [UIApplication sharedApplication].statusBarHidden = YES;
    }else{
        [UIApplication sharedApplication].statusBarHidden = NO;
    }

    [super viewDidAppear:animated];
    
    
}


- (UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleDefault;
}

#pragma mark - Navigation bar button items function

-(void) barButtonItems{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    negativeSpacer.width = -18;
    CALayer *bottomBorder = [CALayer layer];

    bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

    bottomBorder.backgroundColor = navbor.CGColor;
      [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    
    searchbarBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [searchbarBtn setBackgroundColor:[UIColor clearColor]];
    [searchbarBtn setTag:1000];
    [searchbarBtn setFrame:CGRectMake(5+[HSUtility adjustablePadding],0,50,44)];
    [searchbarBtn setImage:[UIImage imageNamed:@"search_btn.png"] forState:UIControlStateNormal];
    [searchbarBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [searchbarBtn addTarget:self action:@selector(searchPageTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:searchbarBtn];
    self.navigationController.view.backgroundColor = whitecolor;

    UIImageView * logoImageView = [[[UIImageView alloc] init] autorelease];
    [logoImageView setFrame:CGRectMake(((delegate.windowWidth-150)/2)+[HSUtility adjustablePadding],7,150,30)];
    [logoImageView setBackgroundColor:[UIColor clearColor]];
    [logoImageView setImage:[UIImage imageNamed:@"app_headerlogo.png"]];
    [logoImageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:logoImageView];
    
    UIButton *advanceSearch = [UIButton buttonWithType:UIButtonTypeCustom];
    [advanceSearch setBackgroundColor:[UIColor clearColor]];
    [advanceSearch setTag:1000];
    [advanceSearch setFrame:CGRectMake(delegate.windowWidth-39+[HSUtility adjustablePadding],0,50,44)];
    [advanceSearch setImage:[UIImage imageNamed:@"search_adv.png"] forState:UIControlStateNormal];
    [advanceSearch addTarget:self action:@selector(advanceSearchTapped) forControlEvents:UIControlEventTouchUpInside];
    [advanceSearch.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:advanceSearch];
    
    
    filterAppliedDot = [[[UIView alloc] initWithFrame:CGRectMake(delegate.windowWidth-50,18,8,8)]autorelease];
    filterAppliedDot.layer.cornerRadius = 4;
    filterAppliedDot.clipsToBounds = true;
    filterAppliedDot.backgroundColor = green_color;
    [leftNaviNaviButtonView addSubview:filterAppliedDot];
    filterAppliedDot.hidden = true;
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark  redirect to Searchpage

-(void) searchPageTapped
{
    
    [searchbarBtn setEnabled:NO];
    SearchResult* pageObj = [[SearchResult alloc]initWithNibName:@"SearchResult" bundle:nil];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

#pragma mark  redirect to AdvanceSearchPage

-(void)advanceSearchTapped
{
    delegate.advancesearchFlag = YES;
    AdvanceSearchPage * advanceSearchPageObj = [[AdvanceSearchPage alloc]initWithNibName:@"AdvanceSearchPage" bundle:nil];
    [self.navigationController pushViewController:advanceSearchPageObj animated:YES];
    [advanceSearchPageObj release];
}

#pragma mark - LocationManager

-(void) getLocationnonvoid
{
    
    locationManager=[[[CLLocationManager alloc] init]autorelease];
    if(IS_OS_8_OR_LATER)
    {
        if ([locationManager respondsToSelector:@selector(requestWhenInUseAuthorization)])
        {
            [locationManager requestWhenInUseAuthorization];
        }
        else
        {
            [locationManager requestAlwaysAuthorization];
        }
    }
    [locationManager setDelegate:self];
    locationManager.distanceFilter = 100.0; //whenever we move
    locationManager.desiredAccuracy = kCLLocationAccuracyBest;
    [locationManager startUpdatingLocation];
    [locationManager startUpdatingHeading];
}

/*- (void)locationManager:(CLLocationManager *)manager
    didUpdateToLocation:(CLLocation *)newLocation
           fromLocation:(CLLocation *)oldLocation
{
    
    CLLocationCoordinate2D location=newLocation.coordinate;
    if ([[delegate.selectedLocationArray objectAtIndex:1]floatValue]==0)
    {
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",location.latitude]];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",location.longitude]];
        
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",location.latitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",location.longitude]];
        [self performSelectorOnMainThread:@selector(getLocationName) withObject:nil waitUntilDone:YES];
    }
}*/

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations
{
    if (locations == nil)
        return;
    CLLocation *location = [manager location];
    CLLocationCoordinate2D coordinate = [location coordinate];
    delegate.defaultlongitude = coordinate.longitude;
    delegate.defaultlatitude = coordinate.latitude;
    if ([[delegate.selectedLocationArray objectAtIndex:1]floatValue]==0)
    {
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",coordinate.latitude]];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",coordinate.longitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",coordinate.latitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",coordinate.longitude]];
        [self performSelectorOnMainThread:@selector(getLocationName) withObject:nil waitUntilDone:YES];
    }
}

-(void) getLocationName
{
    
    CLGeocoder *ceo = [[[CLGeocoder alloc]init]autorelease];
    CLLocation *loc = [[[CLLocation alloc]initWithLatitude:[[delegate.selectedLocationArray objectAtIndex:0]floatValue] longitude:[[delegate.selectedLocationArray objectAtIndex:1]floatValue]]autorelease];
    [ceo reverseGeocodeLocation:loc
              completionHandler:^(NSArray *placemarks, NSError *error) {
                  CLPlacemark *placemark = [placemarks objectAtIndex:0];
                  //String to hold address
                  NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@","];
                  //Print the location to console
                  if (locatedAt!=NULL)
                  {
                      //                      [delegate.selectedLocationArray replaceObjectAtIndex:2 withObject:locatedAt];
                      //                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:locatedAt];
                      [delegate.selectedLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",locatedAt]];
                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",locatedAt]];
                      
                  }
                  if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
                  {
                      [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:0]];//latitude 0
                      [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:1]];//longitude 1
                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:2]];//Current Placemark 2
                  }
                  [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
              }
     ];
}

#pragma mark - Sort value

-(int) sortFunc:(NSString *)sort{
    if([sort isEqualToString:[delegate.languageDict valueForKey:@"popular"]]){
        return 2;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"hightolow"]]){
        return 3;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"lowtohigh"]]){
        return 4;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"urgent"]]){
        return 5;
    }else{
        return 1;
    }
}

-(NSString *)distanceFunc:(NSString *)distance
{
    NSString* noSpaces;
    noSpaces = distance;
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:@" "withString:@""];
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:@"within"withString:@""];
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:delegate.distancestring withString:@""];
    
    
    return noSpaces;
}
-(NSString *) postWithinFunc:(NSString *)sort
{
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
    if([sort isEqualToString:[delegate.languageDict objectForKey:@"last24h"]]){
        return @"last24h";
    }else if([sort isEqualToString:[delegate.languageDict objectForKey:@"last7d"]]){
        return @"last7d";
    }else if([sort isEqualToString:[delegate.languageDict objectForKey:@"last30d"]]){
        return @"last30d";
    }else{
        return @"";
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
    [self.navigationController.navigationBar setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [loadingErrorViewBG setHidden:YES];
}
-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
    [self.navigationController.navigationBar setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    headerview.hidden = NO;
    [bottomrefreshControl endRefreshing];
    [refreshControl endRefreshing];
    [collectionView finishInfiniteScroll];
    });
}
                   


#pragma mark - Reachablity
/**
 To check the network reachablity of the device we are using this function
 */
- (void) reachabilityChanged:(NSNotification *)note
{
    
    Reachability* curReach = [note object];
    NSParameterAssert([curReach isKindOfClass:[Reachability class]]);
    [self updateInterfaceWithReachability:curReach];
}

- (void)updateInterfaceWithReachability:(Reachability *)reachability
{
    
    if (reachability == self.hostReachability)
    {
    }
    if (reachability == self.internetReachability)
    {
        [self configureTextField:@"" imageView:@"" reachability:reachability];
    }
    if (reachability == self.wifiReachability)
    {
        [self configureTextField:@"" imageView:@"" reachability:reachability];
    }
}

- (void)configureTextField:(NSString *)textField imageView:(NSString *)imageView reachability:(Reachability *)reachability
{
    
    NetworkStatus netStatus = [reachability currentReachabilityStatus];
    BOOL connectionRequired = [reachability connectionRequired];
    
    switch (netStatus)
    {
        case NotReachable:        {
            /*
             Minor interface detail- connectionRequired may return YES even when the host is unreachable. We cover that up here...
             */
            connectionRequired = NO;
            break;
        }
        case ReachableViaWWAN:
        {
            break;
        }
        case ReachableViaWiFi:
        {
            break;
        }
    }
    if (connectionRequired)
    {
    }
}


#pragma  mark - filterscroll


-(void) filterscroll
{
    
    [filterScroll setFrame:CGRectMake(0, 0, delegate.windowWidth, 45)];
    [filterScroll setShowsVerticalScrollIndicator:YES];
    [filterScroll setScrollEnabled:YES];
    [filterScroll setBackgroundColor:clearcolor];
    for (UIView *subview in filterScroll.subviews) {
        [subview removeFromSuperview];
    }
    [self.view addSubview:filterScroll];
    
    
    count=0;
    float width=5;

    [filterArray removeAllObjects];
    BOOL categorySelected = FALSE;

    if(![[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:@""]){
        if(![[delegate.HomeSearchArray objectAtIndex:14] isEqualToString:@""]){
            [filterArray addObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:14]]];
        }else{
            [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:13]];
        }
        categorySelected = TRUE;
        count+=1;
    }
    
    if (categorySelected) {
        if ([[delegate.HomeSearchArray objectAtIndex:10] count] != 0) {
        NSArray * filterScrollArray = [delegate.HomeSearchArray objectAtIndex:10];
        for (NSDictionary * filterDict in filterScrollArray) {
            NSString * filter_type = [filterDict valueForKey:@"type"];
            if ([filter_type isEqualToString:@"range"]) {
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]]isEqualToString:@""]) {
                   
                    if (([[filterDict valueForKey:@"sel_min_value"] floatValue] != [[filterDict valueForKey:@"min_value"]floatValue]) || ([[filterDict valueForKey:@"sel_max_value"] floatValue] != [[filterDict valueForKey:@"max_value"]floatValue])) {
                      
                        [filterArray addObject:[NSString stringWithFormat:@"%@ : %@-%@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"sel_min_value"],[filterDict valueForKey:@"sel_max_value"]]];
                        count+=1;
                        
                    }
                }
            }else if ([filter_type isEqualToString:@"dropdown"]){
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]]isEqualToString:@""]) {
                    [filterArray addObject:[NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"child_label"]]];
                    count+=1;
                }
            }else{
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]]isEqualToString:@""]) {
                    [filterArray addObject:[NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"child_label"]]];
                    count+=1;
                }
            }
        }
        }
    }
    
    if(![[delegate.HomeSearchArray objectAtIndex:16] isEqualToString:@""]){
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:16]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:4] isEqualToString:@""]){
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:4]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:5]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:3] isEqualToString:@""]){
        if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])
        {
        }else{
            [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:3]];
            count+=1;
        }
    }
    if(![[delegate.HomeSearchArray objectAtIndex:8]isEqualToString:@""])
    {
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:8]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:9]isEqualToString:@""])
    {
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:9]];
        count+=1;
    }
    
    if ([filterArray count] == 0) {
        if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]){
            filterAppliedDot.hidden = true;
        }
    }else{
            filterAppliedDot.hidden = false;
    }
    
    if(count==0){
        //NSLog(@"THIS IS THE ERROR");
        collectionView.frame = CGRectMake(0, 0, delegate.windowWidth-0, delegate.windowHeight-165);
        [filterScroll setBackgroundColor:clearcolor];
        [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,3,206,44)];
    }else{
        collectionView.frame = CGRectMake(0,45, delegate.windowWidth, delegate.windowHeight-205);
        [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,43,206,44)];
        [filterScroll setBackgroundColor:AppThemeColor];
        if(delegate.bannerEnable)
        {
            loadingErrorViewBG.frame = CGRectMake(0, 140, delegate.windowWidth, 300);
        }
        else
        {
            loadingErrorViewBG.frame = CGRectMake(0, 140, delegate.windowWidth, 300);
        }
    }
    
    [self.view bringSubviewToFront:homePageHeaderTable];
    [self.view sendSubviewToBack:self.collectionView];
    for(int i=0;i<count;i++){
        
        UIView *Filterview =[[[UIView alloc] init]autorelease];
        [Filterview setBackgroundColor:whitecolor];
        Filterview.layer.cornerRadius=14.5;
        Filterview.layer.masksToBounds=YES;
        
        UILabel * filterlable = [[[UILabel alloc] init]autorelease];
        NSString * filterText = [NSString stringWithFormat:@"%@",[filterArray objectAtIndex:i]];
        if ([filterText isEqualToString:@"0-0"]) {
            [filterlable setText:[delegate.languageDict valueForKey:@"giving_away"]];
        }else{
            [filterlable setText:filterText];
        }
        [filterlable setFont:[UIFont fontWithName:appFontRegular size:14]];
        [Filterview addSubview:filterlable];
        
        UIButton * filtercloseBtn = [[[UIButton alloc] init]autorelease];
        [filtercloseBtn setBackgroundImage:[UIImage imageNamed:@"crossImg.png"] forState:UIControlStateNormal];
        [filtercloseBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [filtercloseBtn setTag:i];
        [filtercloseBtn addTarget:self action:@selector(removeFilter:) forControlEvents:UIControlEventTouchUpInside];
        [Filterview addSubview:filtercloseBtn];
        
        [filterScroll addSubview:Filterview];
        
        [Filterview setFrame:CGRectMake(width, 6, filterlable.intrinsicContentSize.width+42, 29)];
        [filterlable setFrame:CGRectMake(10, 0, filterlable.intrinsicContentSize.width, 29)];
        [filtercloseBtn setFrame:CGRectMake(filterlable.frame.size.width+filterlable.frame.origin.x+5, 5, 20, 20)];
        
        width=Filterview.frame.size.width+Filterview.frame.origin.x+5;
        
    }
    [filterScroll setContentSize:CGSizeMake(width, 45)];
    [homePageArray removeAllObjects];
    [originalArray removeAllObjects];
    [videoArray removeAllObjects];
}

-(void) removeFilter:(id) sender
{

    //NSLog(@"filter %@ object %@",[filterArray objectAtIndex:(long)[sender tag]],[delegate.HomeSearchArray objectAtIndex:13]);
    
    if(![[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:@""]){
            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:14]] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]] || [[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
                
                [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:12 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"false"];
                
                NSMutableArray * emptyArray = [[[NSMutableArray alloc] init]autorelease];
                if ([[delegate.HomeSearchArray objectAtIndex:10] count]!=0) {
                    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:emptyArray];
                }
                if ([[delegate.HomeSearchArray objectAtIndex:11] count]!=0) {
                    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:emptyArray];
                }
            }
    }
    
    
    if ([[delegate.HomeSearchArray objectAtIndex:10] count] != 0) {
      
        [self processRemoveFilter:[filterArray objectAtIndex:(long)[sender tag]]];
    }
    if([[delegate.HomeSearchArray objectAtIndex:16] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:4] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:4 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:3] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
    }
    if ([[delegate.HomeSearchArray objectAtIndex:8]isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]])
    {
        [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:9] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
    }
    [homePageArray removeAllObjects];
    [originalArray removeAllObjects];
    [videoArray removeAllObjects];
    [self filterscroll];
    
    [self searchDatasparsing];
}


-(void)processRemoveFilter:(NSString *)searchStr{
        NSArray * filterScrollArray = [delegate.HomeSearchArray objectAtIndex:10];
        for (int i=0; i<filterScrollArray.count; i++) {
          
            NSDictionary * filterDict = [filterScrollArray objectAtIndex:i];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            NSMutableDictionary * filterParams;
            filterParams = [[[NSMutableDictionary alloc] initWithDictionary:filterDict]autorelease];
            if ([filter_type isEqualToString:@"range"]) {
               
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""]) {
                   
                    if (([[filterDict valueForKey:@"sel_min_value"] floatValue] != [[filterDict valueForKey:@"min_value"]floatValue]) || ([[filterDict valueForKey:@"sel_max_value"] floatValue] != [[filterDict valueForKey:@"max_value"]floatValue])) {
                      
                        NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@-%@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"sel_min_value"],[filterDict valueForKey:@"sel_max_value"]];
                        
                        if ([rangeStr isEqualToString:searchStr]) {
                          
                            NSString * minimumRange = [NSString stringWithFormat:@"%.0f",[[filterDict valueForKey:@"min_value"]floatValue]];
                            NSString * maximumRange = [NSString stringWithFormat:@"%.0f",[[filterDict valueForKey:@"max_value"]floatValue]];
                            [filterParams removeObjectForKey:@"sel_max_value"];
                            [filterParams removeObjectForKey:@"sel_min_value"];
                            [filterParams setObject:maximumRange forKey:@"sel_max_value"];
                            [filterParams setObject:minimumRange forKey:@"sel_min_value"];
                            [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                            [HSUtility processFilterArray];
                            break;
                        }
                    }
            }
            }else if ([filter_type isEqualToString:@"dropdown"]){
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]] isEqualToString:@""]) {
                    NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"child_label"]];
                    if ([rangeStr isEqualToString:searchStr]) {
                        [filterParams removeObjectForKey:@"child_label"];
                        [filterParams removeObjectForKey:@"child_id"];
                        [filterParams setObject:@"" forKey:@"child_label"];
                        [filterParams setObject:@"" forKey:@"child_id"];
                        [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                        [HSUtility processFilterArray];
                        break;
                    }

                }
            }else{
            if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]] isEqualToString:@""]) {
                NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict   valueForKey:@"child_label"]];
                if ([rangeStr isEqualToString:searchStr]) {
                    [filterParams removeObjectForKey:@"subparent_label"];
                    [filterParams removeObjectForKey:@"subparent_id"];
                    [filterParams removeObjectForKey:@"child_label"];
                    [filterParams removeObjectForKey:@"child_id"];
                    [filterParams setObject:@"" forKey:@"child_label"];
                    [filterParams setObject:@"" forKey:@"child_id"];
                    [filterParams setObject:@"" forKey:@"subparent_label"];
                    [filterParams setObject:@"" forKey:@"subparent_id"];
                    [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                    [HSUtility processFilterArray];
                    break;
                }
            }
        }
        }
    }


#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    
    [[loadingErrorViewBG subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    UIImageView *loadingErrorImageView = [[[UIImageView alloc]init]autorelease];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, 30, 200, 150);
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
    //    [self.view addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([originalArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
        //        [collectionView setHidden:YES];
        [collectionView setBackgroundColor:[UIColor clearColor]];
        [homeTableview setHidden:true];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
        [homeTableview setHidden:false];
    }
}

#pragma mark - Data parsing


#pragma mark  CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(CGFloat)lat lon:(CGFloat)lon posted_within:(NSString *)posted_within distance:(NSString *)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type filters:(NSString *)filters product_condition:(NSString *)product_condition
{
    
    NSLog(@"api_username :%@ api_password :%@  type :%@  price :%@  search_key :%@  category_id :%@  subcategory_id :%@  user_id :%@  item_id :%@  seller_id :%@  sorting_id :%@  offset :%@  limit :%@  lat :%f  lon :%f  posted_within :%@  distance:%@ filters:%@  product_condition:%@",api_username ,api_password ,type ,price ,search_key ,category_id ,subcategory_id ,user_id ,item_id ,seller_id ,sorting_id ,offset ,limit ,lat ,lon ,posted_within ,distance,filters,product_condition);
    
    
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        NSString * location_info;
        if (lat == 0 || lat == 0.000000) {
            location_info = [NSString stringWithFormat:@"&lat=&lon="];
        }else{
            location_info = [NSString stringWithFormat:@"&lat=%f&lon=%f",lat,lon];
        }
       NSString * search_type;
        if (([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])&&([filterArray count] == 0)) {
            
//        if (promotionsIDs !=nil && ![promotionsIDs isKindOfClass:[NSNull class]]) {
//        if ([promotionsIDs count] == 0) {
//        promotionsIDs = [[NSArray alloc] init];
//        }
//        }
//        if (promotionsIDs ==nil || [promotionsIDs isKindOfClass:[NSNull class]]) {
//        promotionsIDs = [[NSArray alloc] init];
//            search_type = [NSString stringWithFormat:@"&search_type=all"];
//
//        }
//
//        if (promotionsIDs.count == 0){
//        search_type = [NSString stringWithFormat:@"&search_type=all"];
//
//        }else{
//        search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
//        }
//
//        }else{
//        search_type = @"&search_type=";
//        }
//
            
            
                if (promotionsIDs !=nil && ![promotionsIDs isKindOfClass:[NSNull class]]) {
                    if ([promotionsIDs count] == 0) {
                        promotionsIDs = [[[NSArray alloc] init]autorelease];
                    }
                }
                if (promotionsIDs ==nil || [promotionsIDs isKindOfClass:[NSNull class]]) {
                    promotionsIDs = [[[NSArray alloc] init]autorelease];
                }
                if ([[self previousPromotionsIDs] isEqualToString:@""]) {
                    search_type = [NSString stringWithFormat:@"&search_type=all"];
                }
                else {
                    search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
                }
             
            }
            else{
                
//                search_type = [NSString stringWithFormat:@"&search_type=all"];
                if([offset isEqualToString:@"0"]){
                    promotionsIDs = [[[NSArray alloc] init]autorelease];
                    search_type = [NSString stringWithFormat:@"&search_type=all"];

                }else{
                
                search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
                }

            }

        
        NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate;
        
        if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&filters=%@&product_condition=%@%@%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,posted_within,distance,distance_type,lang_type,filters,product_condition,location_info,search_type];
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&filters=%@&product_condition=%@%@%@",restAuth,type,price,search_key,category_id,subcategory_id,item_id,seller_id,sorting_id,offset,limit,posted_within,distance,distance_type,lang_type,filters,product_condition,location_info,search_type];
        }
        NSLog(@"GET ITEMS URL:%@",url);
        NSLog(@"GET ITEMS PARAMS :%@",userUpdate);
        [hts_videoParamsArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&filters=%@&product_condition=%@%@%@",restAuth,type,price,search_key,category_id,subcategory_id,item_id,seller_id,sorting_id,posted_within,distance,distance_type,lang_type,filters,product_condition,location_info,search_type]];
//        [hts_videoParamsArray addObject:userUpdate];
        //NSLog(@"hts_Video_passingParams1: %@",hts_videoParamsArray);
        
//        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=%@&video_id=%@&type=%@",restAuth,offset,limit,user_id,video_id,type];

        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error){
            
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"]){
                    if ([offset  isEqual: @"0"]) {
                        NoMoreItem = false;
                        [homePageArray removeAllObjects];
                        [originalArray removeAllObjects];
                        [videoArray removeAllObjects];
//                        [videoArray removeAllObjects];
                    }
                    NSMutableDictionary *tempDict = [[[NSMutableDictionary alloc]init]autorelease];
                    [tempDict addEntriesFromDictionary:responseDictionary];
                    NSMutableDictionary * defaultDict = [[[NSMutableDictionary alloc]init]autorelease];
                    [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:tempDict type:@"home"]];
                    NSLog(@"Defaultdict:%@",defaultDict);
                    NSMutableDictionary *buynowdict = [[[NSMutableDictionary alloc] init]autorelease];
                    [buynowdict setObject:@"" forKey:@"item"];
                    if([[defaultDict objectForKey:@"Address"] isKindOfClass:ArrayClass]){
                        [buynowdict setObject:@"" forKey:@"address"];
                    }else{
                        [buynowdict setObject:[defaultDict objectForKey:@"Address"] forKey:@"address"];
                        [delegate.buynowArray addObject:buynowdict];
                    }
                    
                    if([[defaultDict objectForKey:@"status"] isEqualToString:@"true"]){
                        
//                        [originalArray removeAllObjects];
                        
                        NSMutableArray *totalArray = [NSMutableArray arrayWithCapacity:0];
                        
                        [totalArray removeAllObjects];
                        
                        [totalArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        
                        
                        [originalArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        
                        NSMutableArray *tempArray = [NSMutableArray arrayWithCapacity:0];
                        
//                        NSMutableArray *videoResultarray = [NSMutableArray arrayWithCapacity:0];
//
//                        NSMutableArray *SeperatedArray = [NSMutableArray arrayWithCapacity:0];
//
//                        NSMutableArray *TempVideoArray = [NSMutableArray arrayWithCapacity:0];
                        
                        for (int i=0;i<[totalArray count]; i++){
                            @autoreleasepool{
                                //NSLog(@"photosCount-->%lu,",(unsigned long)[[[totalArray objectAtIndex:i] objectForKey:@"photos"] count]);
                                //NSLog(@"originalarray --> %@",[totalArray objectAtIndex:i]);
                                if ([[[totalArray objectAtIndex:i] objectForKey:@"photos"] count] != 0) {
                                    //NSLog(@"originalarray222 --> %@",[totalArray objectAtIndex:i]);
                                    [tempArray addObject:[totalArray objectAtIndex:i]];
                                }else if([[[totalArray objectAtIndex:i] objectForKey:@"ResultType"] isEqualToString:@"videos"]){
                                    //NSLog(@"Homepagearrayobject-->%@",[totalArray objectAtIndex:i]);
                                    
                                    //                                [tempArray addObject:[originalArray objectAtIndex:i]];
                                    
                                    //NSLog(@"videoResult-->%@",[[totalArray objectAtIndex:i] objectForKey:@"VideoResult"]);
                                    //                                [videoResultarray addObjectsFromArray:[[originalArray objectAtIndex:i] objectForKey:@"VideoResult"]];
                                    //                                NSLog(@"videoArray-->%@",videoResultarray);
                                    
                                    
                                    //                                for (int i=0;i<[videoResultarray count];i++){
                                    //                                    NSLog(@"Final-->%@",[videoResultarray objectAtIndex:i]);
                                    ////                                    if ([[testVideoArray objectAtIndex:i] count] != 0){
                                    //                                    NSDictionary *videoname = videoResultarray[i];
                                    //                                        [SeperatedArray addObject:videoname];
                                    ////                                    [videoArray addObject:[videoResultarray objectAtIndex:i]];
                                    //
                                    ////                                    }
                                    //                                }
                                    
                                    
//                                    [videoArray addObjectsFromArray:[[originalArray objectAtIndex:i] objectForKey:@"VideoResult"]];
                                    [videoArray addObject:[[totalArray objectAtIndex:i] objectForKey:@"VideoResult"]];
                                    
                                    
                                    
                                    //
                                    
                                }
                                else{
                                    [tempArray addObject:[totalArray objectAtIndex:i]];
                                }
                                
                            }
                        }
                        
                            
//                        [TempVideoArray addObject:SeperatedArray];
//                        NSLog(@"seperatedArray-->%@",SeperatedArray);
                        
//                        [videoArray addObjectsFromArray:SeperatedArray];
                        
                        //NSLog(@"tempArry-->%@",tempArray);
//                        NSLog(@"videoArray-->%@",TempVideoArray);
                        [homePageArray addObjectsFromArray:tempArray];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [collectionView reloadData];
//                            [collectionView layoutIfNeeded];
                        });
//                        [videoArray removeAllObjects];
//                        [videoArray addObjectsFromArray:TempVideoArray];
//                        [videoArray addObject:SeperatedArray];
                        
                        
                        
                        
                        
//                        if ([[[defaultDict objectForKey:@"result"]objectForKey:@"items"] count] < 20) {
//                            NoMoreItem = TRUE;
//                        }
                        
                        
//                        [homePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        
//
//                        [originalArray removeAllObjects];
//                        [originalArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
////                        [homePageArray addObjectsFromArray:originalArray];
//
////                        [videoArray removeAllObjects];
//
//                        NSMutableArray *testarray = [NSMutableArray arrayWithCapacity:0];
//                        NSMutableArray *testVideoArray = [NSMutableArray arrayWithCapacity:0];
//
//                        for(int i=0;i<[originalArray count];i++){
//                            NSDictionary *videoname = originalArray[i];
//
//                            if ([[[originalArray objectAtIndex:i] objectForKey:@"photos"] count] != 0){
//                                NSLog(@"photosCount -->%lu",(unsigned long)[[[originalArray objectAtIndex:i] objectForKey:@"photos"] count]);
//
////                            }else{
//
//                                [testarray addObject:[originalArray objectAtIndex:i]];
//
//
//
//                            }
//
//                            if ([[[originalArray objectAtIndex:i] objectForKey:@"ResultType"] isEqualToString:@"videos"]){
//                                [testVideoArray addObject:videoname[@"VideoResult"]];
//                            }
//                            [homePageArray addObjectsFromArray:testarray];
//
//                            NSMutableArray *videoResultarray = [NSMutableArray arrayWithCapacity:0];
//                            for (int i=0;i<[testVideoArray count];i++){
//                                if ([[testVideoArray objectAtIndex:i] count] != 0){
//                                    [videoResultarray addObject:[testVideoArray objectAtIndex:i]];
//                                }
//                            }
////                            [videoArray removeAllObjects];
//                            [videoArray addObjectsFromArray:videoResultarray];
//
////                            NSLog(@"photosCount -->%lu",(unsigned long)[[[originalArray objectAtIndex:i] objectForKey:@"photos"] count]);
//////
////                            if ([[[originalArray objectAtIndex:i] objectForKey:@"photos"] count] != 0){
////                                NSLog(@"productData --> %@",[originalArray objectAtIndex:i]);
////                                [testarray addObject:[originalArray objectAtIndex:i]];
////                            }else{
////                                if ([[[originalArray objectAtIndex:i] objectForKey:@"ResultType"] isEqualToString:@"videos"]){
////                                    [videoArray addObject:videoname[@"VideoResult"]];
////                                }
////                            }
////                            [homePageArray removeAllObjects];
//
//
//                        }
//                        [homePageArray removeAllObjects];
                        
                        
                        
                        
//                                               for (NSDictionary *result in originalArray) {
//                                                   NSMutableArray *photosArray = result[@"photos"];
//                                                   NSLog(@"PhotosResult %lu %@",(unsigned long)[photosArray count],result[@"item_title"]);
//                                                   NSLog(@"stream_name: %@",photosArray);
//
//                                                   if ([photosArray count]!=0) {
//                                                       [homePageArray addObject:result];
//                                                   }
//
//
//
//                                               }
//                                               NSLog(@"HOMEPAGEARRYA: %@",homePageArray);
//                   //     [videoArray removeAllObjects];
//                        NSLog(@"homepage array %lu", [originalArray count]);
                        
//                        for(int i=0;i<[homePageArray count];i++){
////                            NSDictionary *videoname = homePageArray[i];
////                                [videoArray addObject:videoname[@"VideoResult"]];
                        ///
                        ///
//                        }
//                        NSLog(@"checkVideoResult --> %@",[[[defaultDict objectForKey:@"result"]objectForKey:@"items"] objectForKey:@"VideoResult"]);
//                        [videoArray removeAllObjects];
//                        for (int i=0; i<[originalArray count]; i++){
//                            if ([[[originalArray objectAtIndex:i] objectForKey:@"ResultType"] isEqualToString:@"videos"]){
////                                NSMutableArray *videoResultarray = [NSMutableArray arrayWithCapacity:0];
//                                NSLog(@"checkVideoResult-->%@",[[originalArray objectAtIndex:i] objectForKey:@"VideoResult"]);
////                                [videoArray removeAllObjects];
////                                [videoArray addObjectsFromArray:[[originalArray objectAtIndex:i] objectForKey:@"VideoResult"]];
//                                [videoArray addObject:[originalArray objectAtIndex:i]];
//
//                            }
//                        }
//
//                        NSLog(@"FinalVideoArray--> %@",videoArray);
                        
//                        NSMutableArray *videoResultarray = [NSMutableArray arrayWithCapacity:0];
//
//                        [videoResultarray addObjectsFromArray:[[[defaultDict objectForKey:@"result"]objectForKey:@"items"] objectForKey:@"VideoResult"]];
                        
//                        for (int i=0;i<[videoResultarray count];i++){
//                            NSLog(@"videoResult-->%@",[videoArray objectAtIndex:i]);
//                            if ([[videoArray objectAtIndex:i] count] != 0){
//                                [videoResultarray addObject:[videoArray objectAtIndex:i]];
//                            }
//                        }
//                        [videoArray removeAllObjects];
//                        [videoArray addObjectsFromArray:videoResultarray];
//                        NSLog(@"VIDEORESULTARRAY -> %lu",[videoResultarray count]);
                        //NSLog(@"HomeArray--> %lu",[homePageArray count]);
                        //NSLog(@"VIDEORESULT-> %lu",[videoArray count]);
                        
                        
//                        NSMutableArray *firstArray = [NSMutableArray array];
//                        NSMutableArray *secondArray = [NSMutableArray array];
//
//
//
//                        // Determine the count of elements in the API response
//                        NSUInteger responseCount = [videoArray count];
//
//                        // Determine the split point (e.g., first 20 elements)
//                        NSUInteger splitPoint = MIN(responseCount, 20);
//
//                        // Split the API response into two arrays
//                        if (splitPoint > 0) {
//                            NSRange firstRange = NSMakeRange(0, splitPoint);
//                            [firstArray addObjectsFromArray:[videoArray subarrayWithRange:firstRange]];
//
//                            if (responseCount > splitPoint) {
//                                NSRange secondRange = NSMakeRange(splitPoint, responseCount - splitPoint);
//                                [secondArray addObjectsFromArray:[videoArray subarrayWithRange:secondRange]];
//                            }
//                            NSLog(@"FIRSTARRAY-> %@",firstArray);
//                            NSLog(@"SECONDARRAY-> %@",secondArray);
//
//                            // Now, firstArray contains the first 'splitPoint' elements,
//                            // and secondArray contains the remaining elements (if any)
//                        } else {
//                            // Handle the case where the response array is empty
//                            NSLog(@"API response array is empty");
//                        }
                        if (([defaultDict objectForKey:@"ads"] != NULL) || [defaultDict objectForKey:@"ads"] != [NSNull class]) {
                            promotionsIDs = [[[NSArray alloc] init]autorelease];
                            promotionsIDs = [defaultDict objectForKey:@"ads"];
                        }
                  
                    }
                    if(delegate.bannerEnable)
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            loadingErrorViewBG.frame = CGRectMake(0, 140, delegate.windowWidth, 300);
                            layout.headerHeight = 200+80;
                            if (isBannerEnable)
                            {
                                [self performSelectorOnMainThread:@selector(configureImageSlider) withObject:nil waitUntilDone:YES];
                                isBannerEnable = NO;
                            }
                        });
                    }
                    else
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            loadingErrorViewBG.frame = CGRectMake(0, 85, delegate.windowWidth, 300);
                            layout.headerHeight = 200-80;
                        });
                    }
                    dispatch_async(dispatch_get_main_queue(), ^{
                        // Reload the collection view once, and perform layout updates in a batch for better performance
                        [self.collectionView performBatchUpdates:^{
                            [self.collectionView reloadData];
                        } completion:^(BOOL finished) {
                            // Additional UI updates after reloading the data
                            [self checkIfhavsData];
                            [self stopLoading];
                            
                            // Reload the table view only if necessary
                            [homeTableview reloadData];
                        }];
                    });

                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    dispatch_async(dispatch_get_main_queue(), ^{

                    [HSUtility adminDisable];
                    });

                    
                }else{
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if ([offset  isEqual: @"0"]) {
                            [self stopLoading];
                            [homePageArray removeAllObjects];
                            [originalArray removeAllObjects];
                            [videoArray removeAllObjects];
                            [self checkIfhavsData];
                            [collectionView reloadData];
                            [collectionView layoutIfNeeded];
                            [bottomrefreshControl endRefreshing];
                            [refreshControl endRefreshing];
                            [collectionView finishInfiniteScroll];
                        }
                        else {
                            [self stopLoading];
                            [bottomrefreshControl endRefreshing];
                            [collectionView finishInfiniteScroll];
                            NoMoreItem = TRUE;
                        }
                    });
                }
                if (hideLocation) {
                    hideLocation = false;
                    [self showLocationTip:false];
                }
            }
        }];
        [dataTask resume];
    }
}
- (NSString*)previousPromotionsIDs
{
    NSString* json = nil;
    NSError* error = nil;
    if(![promotionsIDs isEqual:[NSNull null]]){
    if (promotionsIDs.count > 0) {
        NSData *data = [NSJSONSerialization dataWithJSONObject:promotionsIDs options:NSJSONWritingPrettyPrinted error:&error];
        json = [[[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding]autorelease];
        
        return (error ? nil : json);
    }else{
        return @"";
    }
    }
    else {
        return @"";
    }
}
#pragma mark - Data parsing
-(void) defaultDataParsing
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        
        NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    //NSLog(@"result:%@",[responseDictionary objectForKey:@"result"]);
                    //NSLog(@"promotion:%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"]);
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"buynow"] isEqualToString:@"disable"]){
                        delegate.buynowModuleFlag = NO;
                    }else{
                        delegate.buynowModuleFlag = YES;
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"] isEqualToString:@"disable"]){
                        delegate.exchangeModuleFlag = NO;
                    }else{
                        delegate.exchangeModuleFlag = YES;
                    }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"] isEqualToString:@"disable"]){
                        delegate.bannerEnable = NO;
                        [homeTableview setFrame:CGRectMake(0,54,delegate.windowWidth,90)];
                        //NSLog(@"res bannerenable not");
                        
                    }else{
                        delegate.bannerEnable = YES;
                        [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285)];
                        //NSLog(@"res bannerenable yes");
                        @try {
                            [delegate.bannerDetailsArray removeAllObjects];
                            [delegate.bannerDetailsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"bannerData"]];
                        } @catch (NSException *exception) {
                            //NSLog(@"exception %@",exception);
                        } @finally {
                            
                        }
                        
                    }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"] isEqualToString:@"disable"]){
                        delegate.promotionModuleFlag = NO;
                    }else{
                        delegate.promotionModuleFlag = YES;
                    }
//                    [self stopLoading];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }];
        [dataTask resume];
    }
}
#pragma mark  load Data after few second

//Load Home Page Data because of GettingCurrent location need Some Time

-(void) loadDataAfterFewSecond
{
    if (delegate.isProductBeforeLoad){
        [self loadingHomePageData];
    }else{
        dispatch_time_t delay = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC));
        dispatch_after(delay, dispatch_get_main_queue(), ^{ // Load Home Page data after admin and filterdata are fetched
            [self loadDataAfterFewSecond];
        });
    }
}

#pragma mark  Home page ParsingFunction

-(void) loadingHomePageData
{
//    [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:NO];

    latituted = [[delegate.HomeSearchArray objectAtIndex:0] floatValue];
    delegate.langchangeFlag = NO;
    
    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    
    NSString *distanceStr;
    if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
        if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
            //100
            if([delegate.addcategoryFilterDict objectForKey:@"distance"]==nil){
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];

            }else{
                NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
//                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];

            }
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
    }
    

    [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",selectedIndexValue] offset:@"0" limit:@"20" lat:delegate.search_lat lon:delegate.search_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
}


#pragma mark  search result page ParsingFunction

/**
 Loading search datas under this funtion
 */

-(void) searchDatasparsing
{
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
    
    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    
    
   
    NSString *distanceStr;
    if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
        if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
            //100
            if([delegate.addcategoryFilterDict objectForKey:@"distance"]==nil){
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];

            }else{
                NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
//                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];

            }
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
    }

    [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",selectedIndexValue] offset:@"0" limit:@"20" lat:delegate.search_lat lon:delegate.search_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
}

#pragma mark  pulltoRefresh and loadmore ParsingFunction

/**
 Reload functions
 */

- (void)refreshTable
{
    
    //    [delegate adminchecking];
//    [homePageArray removeAllObjects];
//    [collectionView reloadData];
    headerview.hidden = YES;
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
   
    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    NSString *distanceStr;
    if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
        if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
            //100
            if([delegate.addcategoryFilterDict objectForKey:@"distance"]==nil){
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];

            }else{
                NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
//                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];

            }
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
    }

    promotionsIDs = [[[NSArray alloc] init]autorelease];
    
    [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",selectedIndexValue] offset:@"0" limit:@"20" lat:delegate.search_lat lon:delegate.search_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
    
    
}


/**
 Load more functions
 */

- (void)bottomrefreshTable:(void(^)(void))completion
{
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high, 5 for urgent
    
    //-(void)getItems:(NSString *)api_username :(NSString *)api_password :(NSString *)type :(NSString *)price :(NSString *)search_key :(NSString *)category_id :(NSString *)user_id :(NSString *)item_id :(NSString *)seller_id :(NSString *)sorting_id :(NSString *)offset :(NSString *)limit :(NSString *)lat :(NSString *)lon :(NSString *)distance {
    
    if(originalArray.count<19){
        if (videoArray.count == 0){
            [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
            return;
        }
        return;
    }
    
    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    
    NSString *distanceStr;
    if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
        if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
            //100
            if([delegate.addcategoryFilterDict objectForKey:@"distance"]==nil){
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];

            }else{
                NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
//                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];

            }
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
    }

    
//    if([homePageArray count]%20==0 && [homePageArray count]>=20)
    
//   offset=  [NSString stringWithFormat:@"%d",(int)[homePageArray count]]
    if(!NoMoreItem)
    {
        
        if (videoArray.count == 0){
            [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",selectedIndexValue] offset:[NSString stringWithFormat:@"%d",(int)[originalArray count]] limit:@"20" lat:delegate.search_lat lon:delegate.search_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
        }else{
            [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",selectedIndexValue] offset:[NSString stringWithFormat:@"%d",(int)[originalArray count]] limit:@"20" lat:delegate.search_lat lon:delegate.search_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate gettingLanguageCode] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
        }

        
    }
    else
    {
        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
    }
    if(completion) {
        completion();
    }
}



#pragma mark - TableViewDelagate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if(tableView.tag==100)
        return 1;
    else
        return 2;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView.tag==100)
        return 44;
    else{
        if(indexPath.section==0){
            if (delegate.bannerEnable) {
                return 200;
            }else{
                return 0;
            }
        }
        if(indexPath.section==1){
            return 90;
        }
        return 200;
    }
    return 0;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(tableView.tag==100)
        return 1;
    else{
        if(section==0){
            if (delegate.bannerEnable) {
                return 1;
            }else{
                return 0;
            }
        }
        if(section==1){
            return 1;
        }
        return 1;
        return 1;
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
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    //To show current Location
    @try {
        
        if(tableView.tag==100){
            headerview = [[[UIView alloc] init] autorelease];
            // delegate.bannerEnable = NO;
            [headerview setFrame:CGRectMake(3,5,200,34)];
            [headerview setBackgroundColor:whitecolor];
            headerview.layer.cornerRadius=17;
            headerview.layer.masksToBounds=YES;
            headerview.layer.shadowColor = appblackcolor.CGColor;
            headerview.layer.shadowOffset = CGSizeMake(0.0, 0.0);
            headerview.layer.shadowRadius = 2.0;
            headerview.layer.shadowOpacity = 0.5;
            headerview.alpha = 0.9;
            headerview.layer.masksToBounds = NO;
            headerview.userInteractionEnabled = YES;
            [cell.contentView addSubview:headerview];
            
            
            UIImageView * Locationimg = [[[UIImageView alloc]init]autorelease];
            [Locationimg setImage:[UIImage imageNamed:@"locationGreens.png"]];
            [Locationimg setContentMode:UIViewContentModeScaleAspectFit];
            [headerview addSubview:Locationimg];
            //    Locationimg.image = [Locationimg.image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            //    [Locationimg setTintColor:AppThemeColor];
            
            UILabel * headerTextLbl = [[[UILabel alloc]init]autorelease];
            [headerTextLbl setTextColor:headercolor];
            [headerTextLbl setBackgroundColor:clearcolor];
            [headerTextLbl setTextAlignment:NSTextAlignmentLeft];
            [headerTextLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
            [headerTextLbl setBackgroundColor:[UIColor whiteColor]];
            [headerTextLbl setFrame:CGRectMake(32,2,140,32)];
            [Locationimg setFrame:CGRectMake(10,5,15,24)];
            
            //NSLog(@"delegate.HomeSearchArray1 %@",delegate.HomeSearchArray);
            [headerTextLbl setText:[NSString stringWithFormat:@"%@",delegate.search_address]];
            
            headerTextLbl.layer.cornerRadius=17;
            headerTextLbl.layer.masksToBounds=YES;
            
            [headerview addSubview:headerTextLbl];
            
            UIImageView * DropDownLbl = [[[UIImageView alloc]init]autorelease];
            [DropDownLbl setImage:[UIImage imageNamed:@"dropDownImg.png"]];
            [DropDownLbl setContentMode:UIViewContentModeScaleAspectFit];
            [DropDownLbl setFrame:CGRectMake(177,8,15,20)];
            [headerview addSubview:DropDownLbl];
            
            if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])
            {
                [headerTextLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:delegate.search_address]]];
                [headerview setFrame:CGRectMake(34,5,140,34)];
                [headerTextLbl setFrame:CGRectMake(32,2,81,32)];
                [Locationimg setFrame:CGRectMake(10,5,15,24)];
                [DropDownLbl setFrame:CGRectMake(115,5,15,24)];
                if ([filterArray count] == 0) {
                    filterAppliedDot.hidden = true;
                }
            }else{
                filterAppliedDot.hidden = false;
            }
            
            UIButton * filtermapBtn = [[[UIButton alloc] init]autorelease];
            filtermapBtn.layer.cornerRadius=17;
            filtermapBtn.layer.masksToBounds=YES;
            [filtermapBtn addTarget:self action:@selector(mapviewredirect) forControlEvents:UIControlEventTouchUpInside];
            [cell.contentView addSubview:filtermapBtn];
            
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [Locationimg setFrame:CGRectMake(175,5,15,24)];
                [DropDownLbl setFrame:CGRectMake(10,5,15,24)];
                [headerTextLbl setTextAlignment:NSTextAlignmentRight];
                if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])
                {
                    [Locationimg setFrame:CGRectMake(120,5,15,24)];
                }
            }else{
                // [Locationimg setFrame:CGRectMake(10,5,15,24)];
                // [DropDownLbl setFrame:CGRectMake(170,8,15,20)];
            }
            [filtermapBtn setFrame:CGRectMake(0,5,200,34)];
        }
        else{

            if(indexPath.section==0){
                
                bannerScrollView = [UIScrollView new];
                [bannerScrollView setBackgroundColor:whitecolor];
                [bannerScrollView setFrame:CGRectMake(0,0,delegate.windowWidth, 200)];
                bannerScrollView.tag = 2000;
                [bannerScrollView setPagingEnabled:YES];
                bannerScrollView.showsVerticalScrollIndicator = NO;
                bannerScrollView.showsHorizontalScrollIndicator = NO;
                [bannerScrollView setBounces:NO];
                bannerScrollView.delegate = self;
                [bannerScrollView setContentSize:CGSizeMake([delegate.bannerDetailsArray count]*delegate.windowWidth, 0)];
 
                pageIndicator = [[[FlexiblePageControl alloc] initWithFrame:CGRectMake(20, 160, delegate.windowWidth-40, 30)]autorelease];
                pageIndicator.numberOfPages = [delegate.bannerDetailsArray count];
                pageIndicator.pageIndicatorTintColor = whitecolor;
                pageIndicator.currentPageIndicatorTintColor = AppThemeColor;
                
                for(int i=0;i<[delegate.bannerDetailsArray count];i++)
                {
                    UIImageView * imageView = [UIImageView new];
                    [imageView setFrame:CGRectMake(i*delegate.windowWidth,0,delegate.windowWidth,200)];
                    [imageView sd_setImageWithURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:i]objectForKey:@"bannerImage"]]];
                    [imageView setContentMode:UIViewContentModeScaleAspectFill];
                    [imageView.layer setMasksToBounds:YES];
                    [imageView setUserInteractionEnabled:YES];
                    [imageView setTag:i];
                    [bannerScrollView addSubview:imageView];
                    
                    UITapGestureRecognizer *singleTap = [[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bannerGestureTapped:)]autorelease];
                    [imageView addGestureRecognizer:singleTap];
                    
                    [bannerScrollView setContentOffset:CGPointMake(0, 0)];
                }
          
                
                if(delegate.isCalledFlag == NO){
                    delegate.isCalledFlag = YES;
                    [NSTimer scheduledTimerWithTimeInterval:10.0
                                                     target:self
                                                   selector:@selector(advanceSlide)
                                                   userInfo:nil
                                                    repeats:YES];
                    
                }
                [cell.contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
                [cell.contentView addSubview:bannerScrollView];
                [cell.contentView addSubview:pageIndicator];
                [cell.contentView bringSubviewToFront:pageIndicator];
                
            }else if(indexPath.section==1){
                
//                if(indexPath.row==1){
//                    // Initialize the scroll view and set its properties
//                    categoryScrollView = [[UIScrollView alloc] init];  // Use alloc-init instead of new
//                    [categoryScrollView setBackgroundColor:BackGroundColor];
//                    
//                    // Set the content size based on the number of items in the category
//                    [categoryScrollView setContentSize:CGSizeMake([[delegate.getcategoryDict objectForKey:@"category"] count] * 81, 0)];
//                    
//                    // Enable user interaction and scrolling
//                    categoryScrollView.userInteractionEnabled = YES;
//                    [categoryScrollView setScrollEnabled:YES];
//                    [categoryScrollView setShowsVerticalScrollIndicator:NO];
//                    categoryScrollView.showsHorizontalScrollIndicator = NO;
//                    
//                    // Add the scroll view to the cell's content view
//                    [cell.contentView addSubview:categoryScrollView];
//                    
//                    // Set the frame for the scroll view
//                    [categoryScrollView setFrame:CGRectMake(0, 0, delegate.windowWidth, 85)];
//                    
//                    // Check if the category data exists, and if not, delay the reload of the table view
//                    if (![[delegate.getcategoryDict objectForKey:@"category"] count]) {
//                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
//                            [tableView reloadData];
//                        });
//                    }
//                    
//                    // Loop through the categories and add items to the scroll view
//                    for (int i = 0; i < [[delegate.getcategoryDict objectForKey:@"category"] count]; i++) {
//                        // Create imageView for each category image
//                        UIImageView *imageView = [[UIImageView alloc] init];
//                        [imageView setFrame:CGRectMake((i * 100) + 25, 10, 50, 50)];
//                        
//                        // Get and modify the image URL
//                        NSString *cat_imgstr = [NSString stringWithFormat:@"%@", [[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:i] objectForKey:@"category_img"]];
//                        cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
//                        
//                        // Set image using SDWebImage
//                        [imageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
//                        
//                        // Set corner radius and masksToBounds
//                        imageView.layer.cornerRadius = 25;
//                        imageView.layer.masksToBounds = YES;
//                        [imageView setContentMode:UIViewContentModeScaleAspectFit];
//                        
//                        // Enable user interaction for image tap
//                        [imageView setUserInteractionEnabled:YES];
//                        [imageView setTag:i];
//                        
//                        // Add imageView to the scroll view
//                        [categoryScrollView addSubview:imageView];
//                        [imageView release];  // Release imageView to prevent memory leak
//                        
//                        // Create and configure label for category name
//                        UILabel *contentLabel = [[UILabel alloc] init];
//                        [contentLabel setFrame:CGRectMake((i * 100) + 10, imageView.frame.origin.y + imageView.frame.size.height, 80, 30)];
//                        [contentLabel setBackgroundColor:[UIColor clearColor]];
//                        [contentLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
//                        [contentLabel setText:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:i] objectForKey:@"category_name"]];
//                        [contentLabel setTextColor:headercolor];
//                        [contentLabel setTextAlignment:NSTextAlignmentCenter];
//                        [contentLabel setNumberOfLines:2];
//                        
//                        // Add label to the scroll view
//                        [categoryScrollView addSubview:contentLabel];
//                        [contentLabel release];  // Release contentLabel to prevent memory leak
//                        
//                        // Add gesture recognizer to imageView for tap action
//                        UITapGestureRecognizer *imageTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotocategorypage:)];
//                        [imageView addGestureRecognizer:imageTap];
//                        [imageTap release];  // Release gesture recognizer to prevent memory leak
//                    }
//                }else{
                static NSString *cellIdentifier = @"NewvideoTableViewCell";
                NewvideoTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
                // Add UITapGestureRecognizer to the cell's contentView
//                UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellContentViewTapped:)];
//                [cell.contentView addGestureRecognizer:tapGesture];
//                
//                // Set tag with the indexPath.row
//                cell.contentView.tag = indexPath.row;
//                cell.contentView.userInteractionEnabled = YES;
//                cell.collectionViewCell.delegate = self; // Assuming table view controller conforms to the delegate
//                cell.categoryCollectionView.delegate = self;
                cell.backgroundColor = [UIColor clearColor];
                cell.delegate = self;
                if (!cell) {
                    cell = [[NewvideoTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
                }
                
                // Get the category data
                NSArray *categoryData = [delegate.getcategoryDict objectForKey:@"category"];
                
                // Set the category data to the cell
//                [cell setCategoryData:categoryData];
                
                    return cell;
//                }
                
                
            }
        }
    } @catch (NSException *exception) {
        //NSLog(@"Exception in cell%@",exception);
    } @finally {
        
    }
    
    [cell setBackgroundColor:[UIColor clearColor]];
    return cell;
}


#pragma mark TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
}
-(void) reloadHeaderTabel
{
    
    [homePageHeaderTable reloadData];
}
#pragma mark  Redirect to

-(void) mapviewredirect{
    
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [delegate.languageDict valueForKey:@"alert"];
        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:title
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                                        
                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else{
    delegate.advancesearchFlag = YES;
    delegate.FilterFromFlag=@"Home";
    PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
    pageObj.view_from = @"search_home";
    pageObj.delegate = self;
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
    }

}

- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    [homePageHeaderTable reloadData];
    [self showAndHideHomePageHeaderTable];
}
- (void)showAndHideHomePageHeaderTable {
    // Make sure it's visible and ready for animation
    homePageHeaderTable.alpha = 0.0;
    
    // Fade in
    [UIView animateWithDuration:0.5
                          delay:0.0
                        options:UIViewAnimationOptionCurveLinear
                     animations:^{
        homePageHeaderTable.alpha = 1.0;
    } completion:^(BOOL finished) {
        // Stay visible for 3 seconds
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            // Fade out
            [UIView animateWithDuration:0.5
                                  delay:0.0
                                options:UIViewAnimationOptionCurveLinear
                             animations:^{
                homePageHeaderTable.alpha = 0.0;
            } completion:^(BOOL finished) {
            }];
        });
    }];
}
- (CGFloat)imageWithImage:(CGFloat)width maxHeight:(CGFloat)height {
    
    CGFloat oldWidth = 1200;
    CGFloat oldHeight = 500;
    
    CGFloat scaleFactor = (oldWidth > oldHeight) ? width / oldWidth : height / oldHeight;
    
    CGFloat newHeight = oldHeight * scaleFactor;
//    CGFloat newWidth = oldWidth * scaleFactor;
    //    CGSize newSize = CGSizeMake(newWidth, newHeight);
    
    
    return newHeight;
}


#pragma mark - UICollectionViewDefinition

- (UICollectionView *)collectionView {
    /** Definition for CollectionView  **/
    
    
    if (!collectionView) {
        layout = [[[CHTCollectionViewWaterfallLayout alloc] init]autorelease];
        layout.sectionInset = UIEdgeInsetsMake(15,10, 10,10);
        layout.minimumColumnSpacing = 10;
        layout.minimumInteritemSpacing = 10;
        // delegate.bannerEnable = NO;
        
        if(delegate.bannerEnable)
        {
            loadingErrorViewBG.frame = CGRectMake(0, 285, delegate.windowWidth, 300);
            layout.headerHeight = 285;
        }
        else
        {
            loadingErrorViewBG.frame = CGRectMake(0, 85, delegate.windowWidth, 300);
            layout.headerHeight = 85;
        }
        [self noItemFindFunction];
        
        collectionView = [[[UICollectionView alloc] initWithFrame:self.view.bounds collectionViewLayout:layout]autorelease];
        [collectionView addSubview:loadingErrorViewBG];
        collectionView.dataSource = self;
        collectionView.delegate = self;
        collectionView.frame = CGRectMake(0, 0, delegate.windowWidth-0, delegate.windowHeight-175);
        
        collectionView.backgroundColor = [UIColor clearColor];
        [collectionView registerClass:[CHTCollectionViewWaterfallCell class]
           forCellWithReuseIdentifier:CELL_IDENTIFIER];
        [collectionView registerClass:[CHTCollectionViewWaterfallHeader class]
           forSupplementaryViewOfKind:CHTCollectionElementKindSectionHeader
                  withReuseIdentifier:HEADER_IDENTIFIER];
        
    }
    return collectionView;
}


- (NSArray *)cellSizes {
    
    /** Here we mentioned the code for size of collection view cells  **/
    _cellSizes = [NSMutableArray array];
    
    if ([originalArray count] != 0 )
    {
        _cellSizes = [NSMutableArray array];
        [_cellSizes removeAllObjects];
        
        for (NSInteger i = 0; i < [originalArray count]; i++)
        {
            CGSize size;
            UIImageView *sampleImage = [[[UIImageView alloc]init]autorelease];
            [sampleImage setFrame:CGRectMake(0,0,(delegate.windowWidth-30)/2,150)];
            CGSize size1 = [self aspectScaledImageSizeForImageView:sampleImage width:150 height:150];
            size=CGSizeMake(size1.width, size1.height+85);
            _cellSizes[i] =[NSValue valueWithCGSize:size];
        }
    }
    return _cellSizes;
}


- (CGSize) aspectScaledImageSizeForImageView:(UIImageView *)iv width:(float)wid height:(float)hgth
{
    
    float x,y;
    float a,b;
    x = iv.frame.size.width;
    y = iv.frame.size.height;
    a = wid;
    b = hgth;
    
    if ( x == a && y == b ) {           // image fits exactly, no scaling required
        // return iv.frame.size;
    }
    else if ( x > a && y > b ) {         // image fits completely within the imageview frame
        if ( x-a > y-b ) {              // image height is limiting factor, scale by height
            a = y/b * a;
            b = y;
        } else {
            b = x/a * b;                // image width is limiting factor, scale by width
            a = x;
        }
    }
    else if ( x < a && y < b ) {        // image is wider and taller than image view
        if ( a - x > b - y ) {          // height is limiting factor, scale by height
            a = y/b * a;
            b = y;
        } else {                        // width is limiting factor, scale by width
            b = x/a * b;
            a = x;
        }
    }
    else if ( x < a && y > b ) {        // image is wider than view, scale by width
        b = x/a * b;
        a = x;
    }
    else if ( x > a && y < b ) {        // image is taller than view, scale by height
        a = y/b * a;
        b = y;
    }
    else if ( x == a ) {
        a = y/b * a;
        b = y;
    } else if ( y == b ) {
        b = x/a * b;
        a = x;
    }
    
    
    return CGSizeMake(a,b);
    
}

#pragma mark  Life Cycle

/*

- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    
    [super willAnimateRotationToInterfaceOrientation:toInterfaceOrientation duration:duration];
    [self updateLayoutForOrientation:toInterfaceOrientation];
}

- (void)updateLayoutForOrientation:(UIInterfaceOrientation)orientation {
    
    CHTCollectionViewWaterfallLayout *layout =
    (CHTCollectionViewWaterfallLayout *)self.collectionView.collectionViewLayout;
    layout.columnCount = UIInterfaceOrientationIsPortrait(orientation) ? 2 : 3;
}
*/
#pragma mark  UICollectionViewDataSource

-(NSInteger)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout columnCountForSection:(NSInteger)section  //MARK: New CustomWork
{
        return 2;
}
/*
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section { //MARK: New CustomWork
    if(homePageArray.count>0){

        int division = 4;
        int noOfSection = (int)[originalArray count]/division;
        int modVal = (int)[originalArray count] % division;
        int totalSection = 0;
        if(modVal==0){
            totalSection =  noOfSection+1;
        }else{
            totalSection = noOfSection+1;
        }

            if(totalSection-1 == section){ // last section
                if(modVal==0){
                    return 0;
                }
                return modVal;
            }else{
                return division;
            }
    }
//
    else{
//        return [originalArray count];
        return  0;
    }
}
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView { //MARK: New CustomWork
    if(homePageArray.count>0) {
        int noOFSection =  (int)homePageArray.count/4;
        int modSection = homePageArray.count % 4;
        if(modSection!=0){
            return noOFSection+1;
        }
        return noOFSection;
    }else if(videoArray.count!=0){
        int noOFSection =  (int)videoArray.count;
        return noOFSection+1;
    }else{
        return 0;
    }
}


- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView { //MARK: New CustomWork
    if(videoArray.count>0) {
        int division = (int)[videoArray count];
//        if(homePageArray.count>4){
            int noOfSection = (int)[originalArray count]/division;
            int modVal = (int)[originalArray count] % division;
            if(modVal==0){
                return noOfSection+1;//adding +1
            }else{
                return noOfSection+1;
            }
//        }
//        else{
//            return 1;
//        }
    }else{
        return 0;
    }
}
 */

//- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section { //MARK: New CustomWork
//    if(homePageArray.count>0){
////        if (videoArray.count > 0){
//        int division = 4;
//        if (homePageArray.count<4){
//            int division = (int)[homePageArray count]/5;
//        }
//
//            int noOfSection = (int)[homePageArray count]/division;
//            int modVal = (int)[homePageArray count] % division;
//            int totalSection = 0;
//
//            //        if(modVal==0){
//            //            totalSection =  noOfSection+1;
//            //        }else{
//            totalSection = noOfSection+1;
//            //        }
//
//            if(totalSection-1 == section){ // last section
//                //                if(modVal==0){
//                //                    return 0;
//                //                }
//                return modVal;
//            }else{
//                return division;
//            }
//
////        }else{
////            return [homePageArray count];
////        }
//
//
//
//        //
//    }else{
////
//        return 0;
//    }
//}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (homePageArray.count == 0) {
        return 0;
    }
    
    int division = 4; // Default number of items per section
    NSInteger totalItems = homePageArray.count;
    
    // Calculate the number of full sections and remaining items
    int noOfSections = (int)totalItems / division;
    int modVal = (int)totalItems % division;
    
    // Check if this is the last section
    if (section == noOfSections) {
//        return modVal > 0 ? modVal : division; // Return modVal for the last section, or division if modVal is 0 --> If we return like was 4/4=0 & 4%4=1, by defalut 0 section return 4, section also 4 total 8, but total products count is 4.
        return modVal;
    } else {
        return division; // Return the full division count for all other sections
    }
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView { //MARK: New CustomWork
    if(homePageArray.count>0) {
        NSInteger itemCount = homePageArray.count;
//        int noOFSection =  (int)homePageArray.count/4;
//        int modSection = homePageArray.count % 4;
//        if(modSection!=0){
        if(homePageArray.count<=4){
            return 2;
        }
        NSInteger fullSections = itemCount / 4;
        NSInteger remainder = itemCount % 4;
        
        if (remainder > 0) {
            return fullSections + 1; // Add an extra section for the remainder
        } else {
            return fullSections;
        }
//            return noOFSection+1;
//        }
//        return noOFSection;
    }else if(videoArray.count!=0){
        int noOFSection =  (int)videoArray.count;
        return noOFSection+1;
    }else{
        return 0;
    }
}


//
////
//- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView { //MARK: New CustomWork
//    if(originalArray.count>0) {
////        int division = (int)[videoArray count];
//        int division = 5;
//        if (homePageArray.count<4){
//            division = (int)[videoArray count];
//        }
//        if(videoArray.count>0){
//            return division+1;
////            int noOfSection = (int)[originalArray count]/division;
////            int modVal = (int)[originalArray count] % division;
////            if(modVal==0){
////                return noOfSection+1;//adding +1
////            }else{
////                return noOfSection+1;
////            }
//        }
//        else{
//            return 1;
//        }
//    }
//    else
//    {
////        if(homePageArray.count>0){
////            int division = 4;
////            int noOfSection = (int)[originalArray count]/division;
////            int modVal = (int)[originalArray count] % division;
////            if(modVal==0){
////                return noOfSection+1;//adding +1
////            }else{
////                return noOfSection+1;
////            }
////        }else{
////            return 0;
////        }
//
//        return 1;
//    }
//}

- (UICollectionViewCell *)collectionView:(UICollectionView *)loccollectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    CHTCollectionViewWaterfallCell *cell =
    (CHTCollectionViewWaterfallCell *)[loccollectionView dequeueReusableCellWithReuseIdentifier:CELL_IDENTIFIER                                                                                   forIndexPath:indexPath];

    @try {
        int indexpathrow = (int)indexPath.row;
        //Add
            int division = 1;
            if(filterArray.count>0) {
                division = 4;
                
            }
            else {
                division = 4;
            }
            
        
            int noOfSection = (int)[originalArray count]/division;
            int modVal = (int)[originalArray count] % division;
            int totalSection = 0;
//            if(modVal==0){
//                totalSection =  noOfSection+1;
//            }else{
                totalSection = noOfSection+1;
//            }
//            if(homePageArray.count >4){
//                if(totalSection-1 == indexPath.section){ // last section
//                    if(modVal==0){
//                        
//                    }
                    indexpathrow = (int)indexPath.section * division + (int) indexPath.row;
//                    
//                    //                return modVal;
//                }else{
                    //                return 8;
//                    indexpathrow = (int)indexPath.section * division + (int)indexPath.row;
//                }
//            }
//            else{
//                indexpathrow= (int)indexPath.row;
//            }
        
        
        
        UITapGestureRecognizer *singleTap = [[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgestureAction:)]autorelease];
        [cell addGestureRecognizer:singleTap];
        
        
        cell.tag=indexpathrow+10000;
        
        NSLog(@"indexPathRowww-->%d",indexpathrow);
        if ([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"photos"]count]!=0)
        {
            [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]];
        }else{
            if([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"stream_thumbnail"]isEqualToString:@""]){
                [cell.ItemImage setImage:[UIImage imageNamed:@"applogo.png"]];
            }else{
                [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"stream_thumbnail"]]]];
            }
            
        }
        if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"])
        {
            
            if(![[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag)
            {
                
                [cell.productType setText:[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]]];
                
                if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"])
                {
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    
                    [cell.productType setBackgroundColor:redcolor];
                }
                else if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    
                    [cell.productType setBackgroundColor:NameColor];
                }
                //expired display
                else if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"\nonsale"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"onsale"]]];
                    
                    [cell.productType setBackgroundColor:graycolor];
                    
                }
            }else{
                [cell.productType setText:@""];
                [cell.productType setBackgroundColor:clearcolor];
            }
            
        }
        
        else if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"sold"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [cell.productType setBackgroundColor:soldOutColor];
        }
        
        else if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
            [cell.productType setBackgroundColor:[UIColor blackColor]];
        }
        
        
        NSArray * currency =[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
      /*
        if([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]floatValue]!=0 || [[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]floatValue]>=0)

                {
                    [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]]];
                    [cell.priceLbl setTextColor:headercolor];
                }
                else
                {
                    [cell.priceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
                    [cell.priceLbl setTextColor:AppThemeColor];
                }
        */
        NSString *productprice = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"];
        if([productprice isEqual: @"0"] || [productprice integerValue]==0){
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
            [cell.priceLbl setTextColor:AppThemeColor];
        }else{
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]]];
            [cell.priceLbl setTextColor:headercolor];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [cell.productTitleLbl setText:[delegate attributestringtostring:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]]];
        });
//        dispatch_async(dispatch_get_main_queue(), ^{
//            __weak typeof(self) weakSelf = self;
//            [cell.productTitleLbl setText:[weakSelf attributestringtostring:[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"item_title"]]];
//        });
        //NSLog(@"the ItemTitle 1 : %@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]);
        //NSLog(@"the indexpathrow 1 : %d",indexpathrow);

        [cell.productLocation setText:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"location"]];
        double unixTimeStamp =[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"] doubleValue];
//        double unixTimeStamp =[[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"posted_time"] doubleValue];
        NSTimeInterval timeInterval=unixTimeStamp;
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
        NSString *dateString=[dateFormatter stringFromDate:date];
        [cell.PostedTime setText:[NSDate dateDiff:dateString]];
        
        [cell.ItemImage setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height-78)];
        [cell.PlaceholderImage setFrame:CGRectMake(0, cell.frame.size.height-128, cell.frame.size.width,50 )];
        [cell.PostedTime setFrame:CGRectMake(0, cell.frame.size.height-113,  cell.frame.size.width-5,30)];
        [cell.priceLbl setFrame:CGRectMake(10, cell.frame.size.height-78, cell.frame.size.width-15, 30)];
        [cell.productTitleLbl setFrame:CGRectMake(10, cell.frame.size.height-60, cell.frame.size.width-15,30 )];
        [cell.productType setFrame:CGRectMake(cell.frame.size.width-cell.productType.intrinsicContentSize.width-15, -2, cell.productType.intrinsicContentSize.width+10, 30)];
        [cell.productLocation setFrame:CGRectMake(10, cell.frame.size.height-30, cell.frame.size.width-15,30 )];
        [cell.lineView setFrame:CGRectMake(0, cell.frame.size.height-30, cell.frame.size.width, 1)];
        
        [cell.lineView setBackgroundColor:BackGroundColor];
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [cell.priceLbl setTextAlignment:NSTextAlignmentRight];
            [cell.productTitleLbl setTextAlignment:NSTextAlignmentRight];
            [cell.productLocation setTextAlignment:NSTextAlignmentRight];
            [cell.productType setFrame:CGRectMake(15, -2, cell.productType.intrinsicContentSize.width+10, 20)];
        }else{
            [cell.priceLbl setTextAlignment:NSTextAlignmentLeft];
            [cell.productTitleLbl setTextAlignment:NSTextAlignmentLeft];
            [cell.productLocation setTextAlignment:NSTextAlignmentLeft];
        }
        return cell;
        
    } @catch (NSException *exception) {
        //NSLog(@"exception %@",exception);
    } @finally {
        
    }

    return cell;
    
}

- (NSString *)attributestringtostring:(NSString *)attributeString {
    if (!attributeString) {
        return @""; // Return an empty string if the input is nil
    }
    
    @autoreleasepool {
        NSData *data = [attributeString dataUsingEncoding:NSUnicodeStringEncoding];
        if (!data) {
            return @""; // Return if data conversion fails
        }
        
        NSError *error = nil;
        NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:data
                                                                               options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
                                                                    documentAttributes:nil
                                                                                 error:&error];
        if (error) {
            //NSLog(@"Error parsing attributed string: %@", error.localizedDescription);
            [attributedString release]; // Release the allocated object
            return @""; // Return empty if there's an error
        }
        
        NSString *plainString = attributedString.string ?: @""; // Safely extract the plain string
        [attributedString release]; // Release the allocated object
        return plainString;
    }
}




//- (NSString *)attributestringtostring1:(NSString *)attributeString {
//    if (!attributeString) {
//        return @""; // Return an empty string if the input is nil
//    }
//    
//    __block NSString *resultString = @"";
//    
//    @autoreleasepool {
//        NSData *data = [attributeString dataUsingEncoding:NSUnicodeStringEncoding];
//        NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:data
//                                                                               options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
//                                                                    documentAttributes:nil
//                                                                                 error:nil];
//        resultString = attributedString.string;
//    }
//    
//    return resultString ?: @"";
//}

/*
- (UICollectionViewCell *)collectionView:(UICollectionView *)loccollectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    CHTCollectionViewWaterfallCell *cell =
    (CHTCollectionViewWaterfallCell *)[loccollectionView dequeueReusableCellWithReuseIdentifier:CELL_IDENTIFIER
                                                                                   forIndexPath:indexPath];
    
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgestureAction:)];
    [cell addGestureRecognizer:singleTap];
    
    
    cell.tag=indexPath.row+10000;
    @try {
        
        
        if([homePageArray count]!=0){
            if ([[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"photos"]count]!=0)
            {
                [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                
            }else{
                [cell.ItemImage setImage:[UIImage imageNamed:@"defaultuser"]];
            }
            double unixTimeStamp =[[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"posted_time"] doubleValue];
            NSTimeInterval timeInterval=unixTimeStamp;
            NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
            NSString *dateString=[dateFormatter stringFromDate:date];
            [cell.PostedTime setText:[NSDate dateDiff:dateString]];
            
            // [cell.PostedTime setText:[NSString stringWithFormat:@"%@",[[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"posted_time"] uppercaseString]]];
            if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                if(![[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"promotion_type"]]];
                    if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                        [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                        
                        [cell.productType setBackgroundColor:redcolor];
                    }else if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                        [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                        
                        [cell.productType setBackgroundColor:NameColor];
                    }
                }else{
                    [cell.productType setText:@""];
                    [cell.productType setBackgroundColor:clearcolor];
                }
            }else{
                [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
                [cell.productType setBackgroundColor:soldOutColor];
            }
            NSArray * currency =[[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
            NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
            
//            if([[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"price"]intValue]!=0)
            
    if([[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"price"]floatValue]!=0 || [[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"price"]floatValue]>=0)

            {
                [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"price"]]];
                [cell.priceLbl setTextColor:headercolor];
            }
            else
            {
                [cell.priceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
                [cell.priceLbl setTextColor:AppThemeColor];
            }
            
            
            [cell.productTitleLbl setText:[delegate attributestringtostring:[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]]];
            [cell.productLocation setText:[[homePageArray objectAtIndex:indexPath.row]objectForKey:@"location"]];
            
            [cell.ItemImage setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height-78)];
            [cell.PlaceholderImage setFrame:CGRectMake(0, cell.frame.size.height-128, cell.frame.size.width,50 )];
            [cell.PostedTime setFrame:CGRectMake(0, cell.frame.size.height-113,  cell.frame.size.width-5,30)];
            [cell.priceLbl setFrame:CGRectMake(10, cell.frame.size.height-78, cell.frame.size.width-15, 30)];
            [cell.productTitleLbl setFrame:CGRectMake(10, cell.frame.size.height-60, cell.frame.size.width-15,30 )];
            [cell.productType setFrame:CGRectMake(cell.frame.size.width-cell.productType.intrinsicContentSize.width-15, -2, cell.productType.intrinsicContentSize.width+10, 30)];
            [cell.productLocation setFrame:CGRectMake(10, cell.frame.size.height-30, cell.frame.size.width-15,30 )];
            [cell.lineView setFrame:CGRectMake(0, cell.frame.size.height-30, cell.frame.size.width, 1)];
            
            [cell.lineView setBackgroundColor:BackGroundColor];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [cell.priceLbl setTextAlignment:NSTextAlignmentRight];
                [cell.productTitleLbl setTextAlignment:NSTextAlignmentRight];
                [cell.productLocation setTextAlignment:NSTextAlignmentRight];
                [cell.productType setFrame:CGRectMake(15, -2, cell.productType.intrinsicContentSize.width+10, 30)];
            }else{
                [cell.priceLbl setTextAlignment:NSTextAlignmentLeft];
                [cell.productTitleLbl setTextAlignment:NSTextAlignmentLeft];
                [cell.productLocation setTextAlignment:NSTextAlignmentLeft];
            }
            
        }
        return cell;
        
    } @catch (NSException *exception) {
        //NSLog(@"exception %@",exception);
    } @finally {
        
    }
    return cell;
}
*/

- (UICollectionReusableView *)collectionView:(UICollectionView *)loccollectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    
    UICollectionReusableView *reusableView;
   
//    = nil;
//    
//    reusableView.backgroundColor = [UIColor blackColor];
//    reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
//                                                         withReuseIdentifier:HEADER_IDENTIFIER
//                                                                forIndexPath:indexPath];
    if (indexPath.section == 0) {
//        if ([kind isEqualToString:CHTCollectionElementKindSectionHeader]) {
//            reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
//                                                                 withReuseIdentifier:HEADER_IDENTIFIER
//                                                                        forIndexPath:indexPath];
        reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                             withReuseIdentifier:HEADER_IDENTIFIER
                                                                    forIndexPath:indexPath];
        for (UIView *subview in reusableView.subviews) {
            [subview removeFromSuperview];
        }

            [reusableView addSubview:homeTableview];
            //        [reusableView addSubview:categoryScrollView];
            [reusableView setBackgroundColor:clearcolor];
            
//            }
            
            
        //    else if ([kind isEqualToString:CHTCollectionElementKindSectionFooter]) {
        //        reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
        //                                                             withReuseIdentifier:FOOTER_IDENTIFIER
        //                                                                    forIndexPath:indexPath];
        //    }
        //
        return reusableView;
    }else{
        reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                             withReuseIdentifier:HEADER_IDENTIFIER
                                                                    forIndexPath:indexPath];
        if ([kind isEqualToString:CHTCollectionElementKindSectionHeader] && videoArray.count!=0) {
           
            reusableView.backgroundColor = clearcolor;
            if ([homeTableview superview] == reusableView) {
                [homeTableview removeFromSuperview];
            }
            
            UIView *checkView = [[[UIView alloc] init]autorelease];
            checkView.backgroundColor = whitecolor;
            [checkView setFrame:CGRectMake(10, 2, delegate.windowWidth-20, 300)];
            [reusableView addSubview:checkView];
            
            UILabel * VideoLabel = [[[UILabel alloc] init] autorelease];
            VideoLabel.hidden = YES;
            [VideoLabel setFrame:CGRectMake(10, 10, delegate.windowWidth-45, 0)];
            [VideoLabel setText:[delegate.languageDict valueForKey:@"Video_ads"]];
            [VideoLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [VideoLabel setTextColor:AppThemeColor];
            [checkView addSubview:VideoLabel];
//            if ([[videoArray objectAtIndex:indexPath.section-1] count] >= indexPath.section){
            UIScrollView *videoscrollView = [[[UIScrollView alloc] init] autorelease];
            videoscrollView.backgroundColor = clearcolor;
            [videoscrollView setFrame:CGRectMake(0, 0, delegate.windowWidth-20, 300)];
            //            [videoscrollView setContentSize:CGSizeMake([videoArray count]*130, 0)];
//            [videoscrollView setContentSize:CGSizeMake([[videoArray objectAtIndex:indexPath.section -1] count]*200, 0)];
            if([videoArray count]==0){
                [videoscrollView setContentSize:CGSizeMake(1*200, 0)];
            }else{
                if(videoArray.count>indexPath.section-1){
                    [videoscrollView setContentSize:CGSizeMake([[videoArray objectAtIndex:indexPath.section-1] count]*200, 0)];
                }
            }
            videoscrollView.userInteractionEnabled = YES;
            [videoscrollView setScrollEnabled:YES];
            [videoscrollView setShowsVerticalScrollIndicator:NO];
            videoscrollView.showsHorizontalScrollIndicator=NO;
            [checkView addSubview:videoscrollView];
            
    //        layout.headerHeight = 350;
            if([videoArray count]!=0 && videoArray.count>indexPath.section-1){
                //                if(videoArray.count>=indexPath.section-1){

                NSArray * arr = [videoArray objectAtIndex:indexPath.section -1];
                //                for (NSArray *video in videoArray){
                //
                //                }
                
                //                //NSLog(@"arr-->%@",arr);
                
                for(int i=0;i<[arr count];i++)
                {
                    //                NSLog(@"Oakdfjldja %@",arr[i]);
                    UIImageView * videoThumbImageView = [[[UIImageView alloc] init] autorelease];
                    //                NSDictionary *thumImage = arr[i];
                    NSDictionary *thumImage = [arr objectAtIndex:i];
                    NSString * coverImage = thumImage[@"stream_thumbnail"];
                    [videoThumbImageView setFrame:CGRectMake((i*200)+10, 10, 190, 280)];
                    videoThumbImageView.layer.cornerRadius = 5;
                    videoThumbImageView.layer.masksToBounds=YES;
                    videoThumbImageView.contentMode = UIViewContentModeScaleAspectFill;
                    NSString *cat_imgstr =  [NSString stringWithFormat:@"%@%@", coverImageURL, coverImage];
                    cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
                    [videoThumbImageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr]placeholderImage:[UIImage imageNamed:@"VideoThumbnail"]];
                    NSNumber * videoID = thumImage[@"video_id"];
                    self.videoid = [videoID stringValue];
                    NSInteger tagValue = [videoID integerValue];
                    
                    //                NSInteger tagValue = i;
                    
                    [videoThumbImageView setTag: tagValue];
                    [videoThumbImageView setUserInteractionEnabled:YES];
                    [videoscrollView addSubview:videoThumbImageView];
                    
                    //bottom Transperent
                    UIImageView *bottomTransperent = [[[UIImageView alloc] init] autorelease];
                    [bottomTransperent setFrame:CGRectMake(0, videoThumbImageView.frame.size.height - 60, videoThumbImageView.frame.size.width, 60)];
                    //[bottomTransperent setContentMode: UIViewContentModeScaleAspectFill];
                    [bottomTransperent setImage: [UIImage imageNamed:@"ItemTransparentImg"]];
                    [videoThumbImageView addSubview:bottomTransperent];
                    
                    
                    UILabel *VideoName = [[[UILabel alloc] init] autorelease];
                    //     [VideoName setFrame:CGRectMake(7, videoThumbImageView.frame.size.height -40, delegate.windowWidth-45, 15)];
                    [VideoName setFrame:CGRectMake(15, videoThumbImageView.frame.size.height -30, delegate.windowWidth-45, 15)];
                    NSString *productName = thumImage[@"product_name"];
                    [VideoName setFont:[UIFont fontWithName:appFontRegular size:15]];
                    if (productName != NULL){
                        [VideoName setText:[NSString stringWithFormat:@"%@",productName]];
                    }
                    [VideoName setTextColor: whitecolor];
                    [videoThumbImageView addSubview:VideoName];
                    
                    UILabel *priceLabel = [[[UILabel alloc] init] autorelease];
                    //   [priceLabel setFrame:CGRectMake(7, videoThumbImageView.frame.size.height -20, delegate.windowWidth-45, 15)];
                    [priceLabel setFrame:CGRectMake(15, videoThumbImageView.frame.size.height -50, delegate.windowWidth-45, 15)];
                    NSString *currency_code = thumImage[@"currency_symbol"];
                    NSString *productprice = thumImage[@"product_price"];
                    [priceLabel setFont:[UIFont fontWithName:appFontBold size:15]];
                    //                if (productprice != NULL){
                    //                    [priceLabel setText:[NSString stringWithFormat:@"%@ %@",currency_code,productprice]];
                    //                }
                    if([productprice isEqual: @"0"] || [productprice integerValue]==0){
                        //                    [cell.priceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
                        [priceLabel setTextColor:AppThemeColor];
                        [priceLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
                    }else{
                        [priceLabel setText:[NSString stringWithFormat:@"%@ %@",currency_code,productprice]];
                        [priceLabel setTextColor: whitecolor];
                    }
                    
                    [videoThumbImageView addSubview:priceLabel];
                    
                    //MARK: fixes by arun
                    UILabel *productTypeLbl = [[[UILabel alloc] init] autorelease];
                    
                    [productTypeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                    [productTypeLbl setTextColor:whitecolor];
                    [productTypeLbl setTextAlignment:NSTextAlignmentCenter];
                    productTypeLbl.layer.cornerRadius=2;
                    productTypeLbl.layer.masksToBounds=YES;
                    productTypeLbl.numberOfLines=2;
                    
                    if(![[NSString stringWithFormat:@"%@",[thumImage objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag)
                    {
                        
                        [productTypeLbl setText:[NSString stringWithFormat:@"%@",[thumImage objectForKey:@"promotion_type"]]];
                        
                        if([[NSString stringWithFormat:@"\n%@",[thumImage objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"])
                        {
                            [productTypeLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                            
                            [productTypeLbl setBackgroundColor:redcolor];
                        }
                        else if([[NSString stringWithFormat:@"\n%@",[thumImage objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                            
                            [productTypeLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                            
                            [productTypeLbl setBackgroundColor:NameColor];
                        }
                        //expired display
                        else if([[NSString stringWithFormat:@"\n%@",[thumImage objectForKey:@"item_status"]] isEqualToString:@"\nonsale"]){
                            
                            [productTypeLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"onsale"]]];
                            
                            [productTypeLbl setBackgroundColor:graycolor];
                            
                        }
                    }else{
                        [productTypeLbl setText:@""];
                        [productTypeLbl setBackgroundColor:clearcolor];
                    }
                    
                    [productTypeLbl setFrame:CGRectMake(videoThumbImageView.frame.size.width-productTypeLbl.intrinsicContentSize.width-15, -2, productTypeLbl.intrinsicContentSize.width+10, 30)];
                    [videoThumbImageView addSubview:productTypeLbl];
                    
                    
                   
                    
                    
                    UILabel *durationLabel = [[[UILabel alloc] init] autorelease];
                    [durationLabel setFrame:CGRectMake(videoThumbImageView.frame.size.width-45, 10, delegate.windowWidth-45, 15)];
                    [durationLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
                    NSString *playback_duration = thumImage[@"playback_duration"];
                    NSInteger ms = [playback_duration integerValue] / 1000;
                    
                    NSInteger hours = ms / 3600;
                    NSInteger minutes = (ms % 3600) / 60;
                    NSInteger seconds = ms % 60;
                    
                    NSString *formattedDuration;
                    
                    if (hours > 0) {
                        formattedDuration = [NSString stringWithFormat:@"%02ld:%02ld:%02ld", (long)hours, (long)minutes, (long)seconds];
                    } else {
                        formattedDuration = [NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)seconds];
                    }
                    durationLabel.hidden = YES;
                    [durationLabel setText:[NSString stringWithFormat:@"%@",formattedDuration]];
                    [durationLabel setTextColor: whitecolor];
                    [videoThumbImageView addSubview:durationLabel];
                    
                    UIImageView *PlayImage = [[[UIImageView alloc] init] autorelease];
                    [PlayImage setFrame:CGRectMake((videoThumbImageView.frame.size.width/2) -20,(videoThumbImageView.frame.size.height/2) -20, 40, 40)];
                    [PlayImage setImage:[UIImage imageNamed:@"product_play"]];
                    [videoThumbImageView addSubview:PlayImage];
//                    NSLog(@"Hts_params: %@",hts_Video_passingParams);
                    UITapGestureRecognizer *imageTap = [[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoPreviewTapped:)]autorelease];
                    [videoThumbImageView addGestureRecognizer:imageTap];
                    
                }
            }
//            }else{
//                layout.headerHeight = 0;
//            }
        }
        return  reusableView;
    }
}
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout heightForHeaderInSection:(NSInteger)section{                     //MARK: QA Fixes
    if (section == 0){
        if(delegate.bannerEnable)
        {
            return 285;
        }else{
            return 125;
        }
    }

    else{
        if (section > [videoArray count] || videoArray.count==0){
            return 0;
        }
       
        return 0;
    }
}
#pragma mark  CHTCollectionViewDelegateWaterfallLayout
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    
    if([originalArray count]!=0){
        if([homePageArray count]<4){
            if(indexPath.item<[homePageArray count]){
                if (indexPath.section==0){
                    return [self.cellSizes[indexPath.item] CGSizeValue];
                }
                return CGSizeMake(0, 0);
            }
            return CGSizeMake(0, 0);
        }else{
            return [self.cellSizes[indexPath.item] CGSizeValue];
        }
        return [self.cellSizes[indexPath.item] CGSizeValue];
    }else{
        return CGSizeMake(0, 0);
    }
}
//#pragma mark  GestureAction

//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
//{

//    if ([touch.view isKindOfClass:[UITableView class]]) {
//        return NO;
//    }
//    return YES;
//}

-(void)itemgestureAction:(UITapGestureRecognizer *) sender
{
    
    if (!_multiColorLoader.isAnimating) {
        
        delegate.favHomeFlag = YES;
        int tag = (int)sender.view.tag-10000;
        int viewCount =[[[homePageArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[homePageArray objectAtIndex:tag]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            
        }
        if (taptouch) {
            taptouch = NO;
            
            ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
            [itemDetailPageObj detailPageArray:homePageArray selectedIndex:tag];
            itemDetailPageObj.product_Id = [[homePageArray objectAtIndex:tag]objectForKey:@"id"];
            
            if ([[[homePageArray objectAtIndex:tag]objectForKey:@"stream_thumbnail"]isEqualToString:@""]){
            }else{
                itemDetailPageObj.stream_thum =[[homePageArray objectAtIndex:tag]objectForKey:@"stream_thumbnail"];
                itemDetailPageObj.itemPage = @"true";
                itemDetailPageObj.video_id = [[homePageArray objectAtIndex:tag]objectForKey:@"video_id"];
            }
            itemDetailPageObj.refreshInfo = ^(BOOL shouldRefresh) {
                if (shouldRefresh) {
                    // Code to refresh information
//                    NSLog(@"Refreshing information");
                } else {
//                    NSLog(@"Not refreshing information");
                }
            };
            [self.navigationController pushViewController:itemDetailPageObj animated:YES];
            [itemDetailPageObj release];
        }
    }

}
-(void)videoPreviewTapped:(UIGestureRecognizer*) sender                      //MARK: New CustomWork
{
    if (!_multiColorLoader.isAnimating) {
        if (taptouch) {
            dispatch_async(dispatch_get_main_queue(), ^{
                taptouch = NO;
                StoryAllViewController *story = [[[StoryAllViewController alloc]init]autorelease];
                
                // Assuming sender.view.tag is of type NSInteger
                story.videoId = [NSString stringWithFormat:@"%ld", (long)sender.view.tag];
                //NSLog(@"HTS_VIDEO_PARAMS: %@",hts_videoParamsArray);
                story.hts_videoParamsArray = [hts_videoParamsArray mutableCopy];
                //            [story.hts_videoParamsArray addObjectsFromArray:hts_videoParamsArray];
                //   story.hts_Video_passingParams = hts_Video_passingParams;
                if ([filterArray count]!= 0){
                    story.searchyes = @"Yes";
                }
                [self.navigationController pushViewController:story animated:NO];
            });
        }
    }
}
#pragma  mark - scrollviewdelegatemethod

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (scrollView.tag == 2000) {
        [pageIndicator setProgressWithContentOffsetX:scrollView.contentOffset.x pageWidth:scrollView.bounds.size.width];
    }else{
        if (scrollView.contentOffset.y>200) {
            if ([homePageArray count]>2) {
                [homePageHeaderTable setAlpha:1.0];
                [self showLocationTip:true];
            }
        }
    }
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y<200) {
        [self showLocationTip:false];
    }
}

#pragma  mark - Dealloc and memory Warning
- (void)didReceiveMemoryWarning{
    
    [super didReceiveMemoryWarning];
}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kReachabilityChangedNotification object:nil];
    collectionView.delegate = nil;
    collectionView.dataSource = nil;
    [_multiColorLoader release];
    [_cellSizes release];
    [_tabViewControllerObj release];
    [bannerView1 release];
    [videoid release];
    [super dealloc];
}
-(void)advanceSlide
{
    if(bannerScrollView.contentOffset.x+bannerScrollView.frame.size.width == bannerScrollView.contentSize.width)
    {
        [UIView animateWithDuration:0.5 animations:^{
            [bannerScrollView setContentOffset:CGPointMake(0, 0)];
            [homeTableview reloadData];
            
        }];
        
        
    }
    else{
        [UIView animateWithDuration:0.5 animations:^{
            [bannerScrollView setContentOffset:CGPointMake(bannerScrollView.contentOffset.x + bannerScrollView.frame.size.width, 0)];
        }];
    }
}


-(void)arrangeFilterArray:(NSArray *)filters{
    NSMutableArray * newArray = [[[NSMutableArray alloc] init]autorelease];
    for (NSDictionary * dict in filters) {
        NSMutableDictionary * newDict = [[[NSMutableDictionary alloc] init]autorelease];
        NSString * filter_type = [dict valueForKey:@"type"];
        [newDict setObject:[dict valueForKey:@"label"] forKey:@"parent_label"];
        [newDict setObject:[dict valueForKey:@"id"] forKey:@"parent_id"];
        [newDict setObject:filter_type forKey:@"type"];
        
        if([filter_type isEqualToString:@"range"]){
            [newDict setObject:@"" forKey:@"value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"min_value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"sel_max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"sel_min_value"];
        }else if ([filter_type isEqualToString:@"dropdown"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
        }else if ([filter_type isEqualToString:@"multilevel"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
            [newDict setObject:@"" forKey:@"subparent_label"];
            [newDict setObject:@"" forKey:@"subparent_id"];
        }
        [newArray addObject:newDict];
    }
    
    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:newArray];
    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:filters];
    [self filterscroll];
    [self searchDatasparsing];
}

@end


