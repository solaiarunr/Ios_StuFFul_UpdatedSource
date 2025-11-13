//
//  OrderScrollPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YSLContainerViewController.h"

@interface AddressScrollPage : UIViewController<UIGestureRecognizerDelegate>
{
    AppDelegate * delegate;
    YSLContainerViewController *containerObj;
    NSMutableArray * showAddressArray;
    NSMutableArray * showdefaultAddressArray;
    NSInteger * indexadd;
    
    
    
}
@property (nonatomic, strong) NSString *checkaddres;
@property (nonatomic, strong) NSString *indexcheck;
@property (nonatomic, strong) NSString *editaddres;



@end
