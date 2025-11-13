//
//  AdvertiseHistory.h
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvertiseHistory : UIViewController
{
    AppDelegate * delegate;
    NSMutableArray * historyArray;
    UITableView * adHistoryTableView;
    UIView *loadingErrorViewBG;

}
@end

NS_ASSUME_NONNULL_END
