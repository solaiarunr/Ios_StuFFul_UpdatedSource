//
//  shippingDetail.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 20/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"

@interface shippingDetail : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    
    //Class Declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *trackTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *trackBtn;
    UIButton *backBtn;
    UIView * MoreViewPopup;
    
    //Variable Declaration
    NSString * status;
    NSMutableArray * trackDetailArray;
    NSString * type;
    NSString * orderid;
}
@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
-(void)loadtrackValues:(NSString*)order_id type:(NSString*)trackType;
- (IBAction)addEditTracking:(id)sender;


@end
