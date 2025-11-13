//
//  OrderScrollPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YSLContainerViewController.h"

@interface OrderScrollPage : UIViewController<UIGestureRecognizerDelegate>
{
    AppDelegate * delegate;
    YSLContainerViewController *containerObj;
}
@end
