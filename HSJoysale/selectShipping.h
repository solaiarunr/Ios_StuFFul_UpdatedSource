//
//  selectShipping.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 01/10/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"

@interface selectShipping : UIViewController<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIImagePickerControllerDelegate,UIGestureRecognizerDelegate>{
    //Class Declaration
    AppDelegate * delegate;
    
    //Variable Declaration
    NSMutableArray * showAddressArray;
    NSMutableArray * showdefaultAddressArray;
    BOOL addEditFlag;
    NSString * pagefrom;
    UIView *statusBarView;
    BOOL morePopupEnabled;
    int SelectedIndex;
    
    //UI Declartion
    IBOutlet UIView *mainView;
    IBOutlet UITableView *addressTableView;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *addAddressBtn;
    UIView *loadingErrorViewBG; // No Data Alert view
    UIView * MoreViewPopup;
    
}
@property (nonatomic) BOOL isFirst;

- (IBAction)newaddressBtnTapped:(id)sender;
@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
-(void) redirecttoCheckout:(NSString*)frompage ;

@end
