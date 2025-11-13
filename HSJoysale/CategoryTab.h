//
//  CategoryTab.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/05/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitial.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitial.h>

@class AppDelegate;

@interface CategoryTab : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate,GADBannerViewDelegate,GADInterstitialDelegate>
{
    //Class object declaration
    AppDelegate * delegate;
    ASIFormDataRequest * requestASI;
    
    //Variable declaration
    NSMutableArray * categorPageArray;
    BOOL categorySelected;
    //UI Declaration
    IBOutlet UITableView * categoryTable;
    UIView *loadingErrorViewBG;
    UIView *bannerMainView;

}
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;

@end
