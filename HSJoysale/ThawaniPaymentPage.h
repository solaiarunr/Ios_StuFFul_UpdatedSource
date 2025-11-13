//
//  ThawaniPaymentPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 29/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import "BLMultiColorLoader.h"

@interface ThawaniPaymentPage : UIViewController<UIGestureRecognizerDelegate,WKNavigationDelegate>{
    //Class Declaration
    AppDelegate * delegate;
    
    //Variable declaration
    NSMutableArray * helpContent;
    NSURL *checkurl;
    NSString * symbol;
    NSString * totalprice;
    NSArray * promoteArray;
    NSMutableArray * ptomote;
    NSObject * neew;
    NSInteger * selec;
//    NSString * pagefrom;
    NSString * pagefroms;

    WKWebView *detailWebView;
  //  UIActivityIndicatorView *indicatorview;
    
    //UI Declaration
    IBOutlet UIView *mainView;
}
-(void)loadcontent:(NSMutableArray *)helpcontent;
-(void)PromotionData:(NSString *)ID;
@property (nonatomic,assign) NSDictionary * infoDict;
@property (nonatomic, strong) NSString * viewType;
@property (nonatomic, strong) NSString * promote;
@property (nonatomic, strong) NSMutableArray * prodctpromote;
//@property (nonatomic) NSInteger * prodctselect;
@property (nonatomic, assign) NSInteger prodctselect;
//@property (nonatomic, strong) NSString * prodctselect;
@property (nonatomic, strong) NSArray * promotearr;
@property (nonatomic, strong) NSString * urlContent;
@property (nonatomic, strong) NSString * selectplanpromote;
@property (nonatomic, strong) NSString * titlelbl;
@property (nonatomic, strong) NSString * webbenner;
@property (nonatomic, strong) NSString * shippingID;

@property (nonatomic, strong) NSString * Transaction_Completed;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
//@property (weak,nonatomic) WKNavigation *webView;
//-(void) redirecttoCheckout:(NSString*)frompage ;
-(void) redirecttoCheckouts:(NSString*)frompages ;

@end
