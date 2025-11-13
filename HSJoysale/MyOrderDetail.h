//
//  MyOrderDetail.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"
#import "TPFloatRatingView.h"

@interface MyOrderDetail : UIViewController<UITableViewDelegate,UITableViewDataSource,UIPrintInteractionControllerDelegate,UIGestureRecognizerDelegate>{
    //class declaration
    AppDelegate * delegate;
    
    //UI declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *orderDetailTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *chatsellerBtn;
    UIButton *backBtn;
    UIView * MoreViewPopup;
    UIView *statusBarView;

    
    //Variable declaration
    NSMutableArray * orderDetailArray;
    NSString * status;
    NSString * type;
    NSString* documentDirectoryFilename;

}
- (IBAction)chatBtnTapped:(id)sender;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) KOPopupView *popup;

-(void)loadorderDetailValues:(NSMutableArray*)orderArray :(NSString*)order_type;
//-(void)loadorderValues:(NSString*)orderid;

@end
