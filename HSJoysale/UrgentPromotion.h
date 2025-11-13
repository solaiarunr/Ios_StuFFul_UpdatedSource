//
//  UrgentPromotion.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 28/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"

@interface UrgentPromotion : UIViewController<UITableViewDelegate,UITableViewDataSource>
{
    AppDelegate * delegate;
    
    IBOutlet UIView *mainView;
    IBOutlet UITableView *urgentTableview;
    UIView *loadingErrorViewBG;

    NSMutableArray * urgentPromotionArray;

}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
