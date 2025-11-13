//
//  createPromotion.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "ASIFormDataRequest.h"
#import "Braintree/BraintreeCore.h"
#import "BraintreeDropIn/BraintreeDropIn.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"

@interface createPromotion : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    //Class declaration
    AppDelegate * delegate;

    //UI Decalration
    IBOutlet UIView *MainView;
    IBOutlet UIView *ButtonView;
    IBOutlet UIView *PromoteView;
    IBOutlet UITableView *UrgentTableview;
    IBOutlet UITableView *AdvertisementTableview;
    IBOutlet UIButton *UrgentBtn;
    IBOutlet UIButton *AdvBtn;
    IBOutlet UIButton *promoteBtn;
    UIButton *backBtn ;
    UIView *statusBarView;

    //Variable decalration
    NSMutableArray *promoteArray;
    NSMutableArray * productDetailArray;
    int selectedPlan;
    BOOL paymentFlag;
}
@property (nonatomic, strong) NSString *braintreeClient;
@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

-(void)loadproductHeaderValues:(NSMutableArray*)productDetailarray;

- (IBAction)promoteBtnTapped:(id)sender;
- (IBAction)UrgentBtnTapped:(id)sender;
- (IBAction)AdvBtnTapped:(id)sender;


@end
