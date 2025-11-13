//
//  ReviewDetailPage.h
//  HSJoysale
//
//  Created by BTMani on 16/01/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TPFloatRatingView.h"
#import "UIImage+EZAdditions.h"
#import "BLMultiColorLoader.h"
@class AppDelegate;
@interface ReviewDetailPage : UIViewController<UITableViewDelegate,UITableViewDataSource>
{
    IBOutlet UITableView * reviewTableView;
    AppDelegate * delegate;
    NSMutableArray * myreviewArray;
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
    NSString * tempUserId;


}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
