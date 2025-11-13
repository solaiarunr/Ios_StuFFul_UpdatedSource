//
//  safetyTips.h
//  HSJoysale
//
//  Created by Hitasoft on 05/03/18.
//  Copyright © 2018 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
@interface safetyTips : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    
    //Variable declaration
    NSMutableArray * helpContent;
    
    WKWebView *detailWebView;
    
    
    //UI Declaration
    IBOutlet UIView *mainView;
    IBOutlet UITableView *helpDetailTableview;
}
-(void)loadcontent:(NSMutableArray *)helpcontent;

@end
