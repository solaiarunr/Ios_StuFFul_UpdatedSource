//
//  EditTrackDetail.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 21/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"

@interface EditTrackDetail : UIViewController<UITableViewDelegate,UITableViewDataSource,UITextViewDelegate,UIGestureRecognizerDelegate>{
    
    //Class Declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *trackTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *trackBtn;
    UIButton *backBtn;
    UIView * MoreViewPopup;
    UIView * PickerBGView;
    UIView *pickerview;
    UIDatePicker *myPickerView;
    UITextView *actifText;

    //Variable Declaration
    NSDateFormatter *_formatter;
    NSString * status;
    NSMutableArray * trackDetailArray;
    NSMutableArray * temptrackDetailArray;
    NSString * type;
    NSString * orderid;
    int pickerSelectedIndex;
    time_t unixTime;

}
@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
-(void)loadtrackValues:(NSString*)order_id type:(NSString*)trackType;
- (IBAction)addEditTracking:(id)sender;


@end
