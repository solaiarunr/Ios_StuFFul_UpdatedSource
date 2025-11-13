//
//  HomePage.h
//  HSJoysale
//
//  Created by BTMANI on 01/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>
#import "UINavigationBar+Helper.h"
#import "ASIFormDataRequest.h"
#import "CHTCollectionViewWaterfallLayout.h"
#import "GridView.h"
#import "SMPageControl.h"
#import "BLMultiColorLoader.h"
#import "JOLImageSlider.h"
#import <FlexiblePageControl/FlexiblePageControl-Swift.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitial.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitial.h>
#import "NewvideoTableViewCell.h"


@class AppDelegate;
@interface HomePage : UIViewController<UITableViewDataSource,CollectionViewCellDelegate, UITableViewDelegate, UISearchBarDelegate, CLLocationManagerDelegate, UICollectionViewDataSource, UICollectionViewDelegate, CHTCollectionViewDelegateWaterfallLayout, UIGestureRecognizerDelegate, UIScrollViewDelegate, JOLImageSliderDelegate,GADBannerViewDelegate,GADInterstitialDelegate>
{
    //ClassDeclaration
    AppDelegate * delegate; //Access Appdelegate Datas
    CHTCollectionViewWaterfallLayout *fallLayout; //for collectionView
    CLLocationManager * locationManager;
    JOLImageSlider *imageSlider;
    FlexiblePageControl * pageIndicator;
    //UI Declaration
    IBOutlet UITableView * homePageHeaderTable; // to Show Selected or currentLocation
    IBOutlet UITableView * homeTableview; // to Show Selected or currentLocation
    UILabel *noitemLbl;  // Its used to display home page list
    UIScrollView *filterScroll;
    UIButton *searchbarBtn; // Navigation Search button
    UIView *loadingErrorViewBG; // No Data Alert view
    UIView *headerview;
    UIView *statusBarView;
    NSString *distancetype;
    //Its used to store refresh control datas
    UIRefreshControl * refreshControl;
    UIRefreshControl * bottomrefreshControl;
    
    //Variable declaration
    NSDateFormatter * dateFormatter; // Date formater for format unix time stamp to date
    NSMutableArray * filterArray;  // For Filter Selection
    NSMutableArray * homePageArray; // Its used to store home page datas
    NSMutableArray * videoAddArray; // Its used to store videos page datas
    NSMutableArray * videoArray; // Its used to store videos page datas
    NSMutableArray * originalArray;
    NSMutableArray * hts_videoParamsArray; // Its used to store params datas
    
    int count; // for filter scroll
    float latituted;
    
    UIScrollView * bannerScrollView;
    UIScrollView * categoryScrollView;
    UIScrollView * videoScrollView;
    CHTCollectionViewWaterfallLayout *layout;
    
    BOOL isBannerEnable;
    BOOL isCategoryAnimated;
    BOOL isApiCalled;
    BOOL taptouch;
    BOOL isLocationShow;
    BOOL hideLocation;
    BOOL categoryreload;
    UIView * filterAppliedDot;
    NSArray * promotionsIDs;
    BOOL NoMoreItem;
    UIView *bannerMainView;
    int offsetinteger;


}
/**
 To parse advance search datas in the home page
 */
-(void) searchDatasparsing;
@property (nonatomic, strong) IBOutlet UICollectionView *collectionView;
@property (nonatomic,retain) TabViewController * tabViewControllerObj;
@property (assign, nonatomic) NSUInteger pagesCount;
@property (nonatomic, strong) NSString *videoid;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;


@end

