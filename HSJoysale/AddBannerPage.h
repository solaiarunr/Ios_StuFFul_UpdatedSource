//
//  AddBannerPage.h
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Braintree/BraintreeCore.h"
#import "BraintreeDropIn/BraintreeDropIn.h"
#import "BLMultiColorLoader.h"

@interface AddBannerPage : UIViewController
{
    AppDelegate * delegate;
    UIImageView * webImgView;
    UIImageView * appImgView;
    UILabel * webInfoLbl;
    UILabel * appInfoLbl;
    UIButton * webBtn;
    UIButton * appBtn;
    UILabel *  detailLbl;
    BOOL appImgUploaded;
    BOOL webImgUploaded;
    UIButton * webCloseBtn;
    UIButton * appCloseBtn;
    NSString * pickFor;
    UIDatePicker * startDatePicker;
    UIDatePicker * endDatePicker;
    
    UITextField * startDateTF;
    UITextField * endDateTF;
    UIToolbar * doneToolBar;
    NSString * totalamount;
    
    
    NSString * dateFrom;
    NSString * startDate;
    NSString * endDate;
    UITextField * appLinktTF;
    UITextField * webLinktTF;
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@property (nonatomic, assign) NSDictionary * infoDict;
//@property (nonatomic, assign) NSString * startDate;
//@property (nonatomic, assign) NSString * endDate;
@property (nonatomic, assign) NSString * braintreeClient;
@property (nonatomic, assign) NSString * appBannerName;
@property (nonatomic, assign) NSString * webBannerName;

-(void)setInfo:(NSDictionary * )info;
@end

