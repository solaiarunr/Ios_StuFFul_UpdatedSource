//
//  MessagePage.h
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "MessageDetailPage.h"
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitial.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitial.h>


@interface MessagePage : UIViewController<UITableViewDataSource,UITableViewDelegate,MessagePageReload,GADBannerViewDelegate,GADInterstitialDelegate>
{

    //Class Declaration
    AppDelegate * delegate;

    //Variable Declaration
    NSDateFormatter * dateFormatter;
    NSMutableArray * messagePageArray;
    UIView *bannerMainView;

    //UI Declaration
    IBOutlet UITableView * messageTableView;
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
    
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property (nonatomic, strong) NSString *newvalue;

@end
