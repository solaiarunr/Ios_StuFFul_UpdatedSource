//
//  Myorder.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "UIImage+EZAdditions.h"
#import "TPFloatRatingView.h"

@interface Myorder : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate,TPFloatRatingViewDelegate>
{
    //Class declaration
    AppDelegate * delegate;
    
    //UI declaration
    IBOutlet UIView *mainView;
    IBOutlet UITableView *myorderTableview;
    UIRefreshControl * refreshControl;
    UIView *loadingErrorViewBG;
    
    //Variable declaration
    NSMutableArray * myorderArray;
    NSDateFormatter * dateFormatter;

}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
