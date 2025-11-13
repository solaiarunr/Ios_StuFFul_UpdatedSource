//
//  PaymentInfoPage.h
//  HSJoysale
//
//  Created by Roby on 26/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"

NS_ASSUME_NONNULL_BEGIN
@class AppDelegate;

@protocol paymentDetailDelegate<NSObject>

- (void)updatedsuccessfully;
@end


@interface PaymentInfoPage : UIViewController<UITableViewDelegate,UITableViewDataSource>
{
    AppDelegate * delegate;
   
    
    UIView * MoreViewPopup;
    UIView * PickerBGView;
    UIToolbar *toolBarnumber;
    UIView *pickerview;
    NSString*BankId;
    NSString*bankidcode;
    NSString*bank;
    NSString*countryID;
    UIPickerView *myPickerView;
    int bankselect;
    int code;
    IBOutlet UITableView *bankTable;
    
    int pickerSelectedIndex;
    NSString * pagefroms;

}
@property (retain, nonatomic) IBOutlet UIView *containerView;

@property (retain, nonatomic) IBOutlet UILabel * privateKeyLbl;
@property (retain, nonatomic) IBOutlet UITextField *privateKeyTF;
@property (retain, nonatomic) IBOutlet UILabel *publicKeyLbl;
@property (retain, nonatomic) IBOutlet UITextField *publicKeyTF;
@property (retain, nonatomic) IBOutlet UILabel *countryLbl;
@property (retain, nonatomic) IBOutlet UITextField *countryTxt;
@property (retain, nonatomic) IBOutlet UIView *bankView;
@property (retain, nonatomic) IBOutlet UIButton *contryBtn;

//@property (retain, nonatomic) IBOutlet UITableView *bankTable;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (retain, nonatomic)  NSDictionary * stripeDict;
@property (retain, nonatomic)  NSArray * razorDict;
@property (nonatomic,assign) NSDictionary * infoDict;

@property (nonatomic, weak) id<paymentDetailDelegate> delegate;
-(void) redirecttoCheckouts:(NSString*)frompages ;

@end

NS_ASSUME_NONNULL_END
