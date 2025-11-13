//
//  AddEditAddress.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 22/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"

@interface AddPickupAddress : UIViewController<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIPickerViewDelegate,UIPickerViewDataSource,UIGestureRecognizerDelegate>{
    
    //Class Declaration
    AppDelegate * delegate;
    
    
    IBOutlet UIView *MainView;
    
    IBOutlet UIButton *saveBtn;
    IBOutlet UITableView *trackTableview;
    IBOutlet UIView *footerView;
    
    //UI Declaration
//    IBOutlet UIView *Main_View;
//    IBOutlet UITableView *track_Tableview;
//    IBOutlet UIView *footer_View;
//    IBOutlet UIButton *save_Btn;
    UIButton *backBtn;
    UIView * MoreViewPopup;
    UIView * PickerBGView;
    UIView *pickerview;
    UIPickerView *myPickerView;
    UITextField *actifText;
    UIToolbar *toolBarnumber;
    UIToolbar *toolBar;

    //Variable Declaration
    NSString * status;
    NSMutableArray * addressDetailArray;
    NSMutableArray * tempaddressDetailArray;
    NSString * type;
    NSString * buyNowtype;
    int pickerSelectedIndex;
}
@property (nonatomic, strong) KOPopupView *popup;
@property (nonatomic) BOOL isFirst;
@property (nonatomic, strong) NSString * titlelbl;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
-(void)loadaddressValues:(NSMutableArray*)addressArray type:(NSString*)addresstype buynow:(NSString*)buynowtype;
- (IBAction)savebtnTapped:(id)sender;


@end
