//
//  HelpDetailPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 29/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface HelpDetailPage : UIViewController<UIGestureRecognizerDelegate>{
    //Class Declaration
    AppDelegate * delegate;
    
    //Variable declaration
    NSMutableArray * helpContent;
    
    WKWebView *detailWebView;

    
    //UI Declaration
    IBOutlet UIView *mainView;
}
-(void)loadcontent:(NSMutableArray *)helpcontent;
@property (nonatomic, strong) NSString * viewType;
@property (nonatomic, strong) NSString * tipsContent;

@end
