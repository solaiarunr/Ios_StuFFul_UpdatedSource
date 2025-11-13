//
//  CheckoutPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 01/10/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"
#import "Braintree/BraintreeCore.h"
#import "BraintreeDropIn/BraintreeDropIn.h"
#import "ShowAddress.h"




@interface CheckoutPage : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    //class declaration
    AppDelegate * delegate;
    
    //UI declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *checkoutTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *payButton;
    UIButton *backBtn;
    UIView *statusBarView;
   
    NSString * pagefrom;

    NSString*addcheckout;

  //  id <MyFirstControllerDelegate> delegates;
    //Variable declaration
    BOOL paymentFlag;
    BOOL addressFlag;


}

@property (nonatomic, strong) NSString * shippingId;

@property (retain, nonatomic) IBOutlet UILabel *secureLbl;
@property (retain, nonatomic) IBOutlet UIImageView *secuImg;

- (IBAction)payBtnTapped:(id)sender;
@property (nonatomic, strong) NSString *braintreeClient;
@property (nonatomic, strong) NSString *buyercommission;
@property (nonatomic, retain) NSString *data;
@property (nonatomic, retain) NSString *backcheckout;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) KOPopupView *popup;

//@property (nonatomic,assign)  id <MyFirstControllerDelegate> delegates;

@end




