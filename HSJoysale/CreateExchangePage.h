//
//  CreateExchangePage.h
//  HSJoysale
//
//  Created by BTMANI on 24/08/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"

@interface CreateExchangePage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    
    //UI Declaration
    UITableView *ExchangeTableview;
    UIView *loadingErrorViewBG; // No Data Alert view

    //Variable Declaration
    NSMutableArray * exchangePageArray;
    NSMutableArray * exchangeDataArray;
    int imageSelectedIndex;
    BOOL ExchangeBtnFlag;
    
    
}
-(void) getExchangePageDate:(NSMutableArray*)localexchangeArray;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
