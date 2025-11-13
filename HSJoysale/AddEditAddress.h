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

@interface AddEditAddress : UIViewController<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIPickerViewDelegate,UIPickerViewDataSource,UIGestureRecognizerDelegate>{
    
    //Class Declaration
    AppDelegate * delegate;
    UIToolbar *toolBar;
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *trackTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *saveBtn;
    UIButton *backBtn;
    UIView * MoreViewPopup;
    UIView * PickerBGView;
    UIView *pickerview;
    UIPickerView *myPickerView;
    UITextField *actifText;
    UIToolbar *toolBarnumber;
    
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
