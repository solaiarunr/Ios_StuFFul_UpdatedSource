//
//  ProfileDetailPage.h
//  HSJoysale
//
//  Created by HTS-Product on 12/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "KOPopupView/KOPopupView.h"
#import "MyListingPage.h"
#import "LikeProducts.h"
#import "Followers.h"
#import "following.h"
#import "ReviewDetailPage.h"
#import "MXSegmentedPager/MXSegmentedPagerController.h"
#import "TPFloatRatingView.h"
#import "MXParallaxHeader/MXParallaxHeader.h"

NS_ASSUME_NONNULL_BEGIN
@class AppDelegate;

@interface ProfileDetailPage : MXSegmentedPagerController <MXSegmentedPagerDataSource,MXSegmentedPagerDelegate,MXParallaxHeaderDelegate>
{
    AppDelegate * delegate;
    MyListingPage * myListingPageObj;
    LikeProducts * myLikesPageObj;
    Followers * followerPageObj;
    following * followingPageObj;
    ReviewDetailPage * reviewDetailPageObj;
    TPFloatRatingView * ratingView;
    NSMutableArray * userIDValue;
    NSMutableDictionary * userInfoDict;
    UILabel * nameLbl;
    UILabel * ratingcountLbl;
    UIImageView * userImg;
    UIImageView * phoneIcon;
    UIImageView * facebookIcon;
    UIImageView * emailIcon;
    UIButton * settingBtn;
    UIButton * followBtn;

    UIButton *backBtn;
    UIView * headerView;
    UIView * topView;
    UILabel * barFullnameLbl;
    UILabel * barUsernameLbl;
    UIImageView * barUserImg;
    BOOL isOwnProfile;

}
-(void) loadingUserDetails:(NSString *)userId;


@end

NS_ASSUME_NONNULL_END
