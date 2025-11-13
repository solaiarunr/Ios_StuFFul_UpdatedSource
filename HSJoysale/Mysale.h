//
//  Mysale.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "UIImage+EZAdditions.h"
#import "TPFloatRatingView.h"

@interface Mysale : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>
{
    AppDelegate * delegate;
    
    IBOutlet UIView *mainView;
    IBOutlet UITableView *mysaleTableview;
    UIRefreshControl * refreshControl;
    UIView *loadingErrorViewBG;
    
    NSMutableArray * mysaleArray;
    NSDateFormatter * dateFormatter;
    
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
