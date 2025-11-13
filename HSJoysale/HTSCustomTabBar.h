//
//  HTSCustomTabBar.h
//  
//
//  Created by Hitasoft on 19/06/2010.
//  Copyright 2010 Hitasoft IT All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

@class AppDelegate;
@class PKImagePickerViewController;

@interface HTSCustomTabBar : UITabBarController<UINavigationControllerDelegate,UIImagePickerControllerDelegate,
UINavigationBarDelegate,GADBannerViewDelegate> {
    
    //Class Declaration
    AppDelegate *theApp;
    AppDelegate * delegate;

    //UI Declaration
    UIButton *buttonOne;
	UIButton *buttonTwo;
	UIButton *buttonThree;
	UIButton *buttonFour;
    UIButton *buttonFive;
    UIImageView *footerBackG;
    NSString *adsenseid;

}
@property (nonatomic, strong) PKImagePickerViewController *imagePicker;
@property (nonatomic, retain) UIButton *buttonOne;
@property (nonatomic, retain) UIButton *buttonTwo;
@property (nonatomic, retain) UIButton *buttonThree;
@property (nonatomic, retain) UIButton *buttonFour;
@property (nonatomic, retain) UIButton *buttonFive;
@property (nonatomic, retain) UIImageView *footerBackG;
@property (nonatomic, retain) UILabel * labelNoti;
@property (nonatomic, retain) UILabel * labelProfile;
@property (strong, nonatomic) IBOutlet UIView *bannerView_1;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;

- (void)hideTabBar;
- (void)addCustomElements;
- (void)selectTab:(int)tabID;
- (void)clearCountsLbl;
- (void)hideNewTabBar;
- (void)showNewTabBar;
- (void)countUpdate;
@end
