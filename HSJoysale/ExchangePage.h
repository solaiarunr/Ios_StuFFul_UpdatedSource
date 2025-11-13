//
//  ExchangePage.h
//  HSJoysale
//
//  Created by BTMANI on 16/07/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"

@class AppDelegate;
@interface ExchangePage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    //Class Declaration
    AppDelegate * delegate;

    //UI Declaration
    IBOutlet UITableView * exchangeTableView;
    IBOutlet UIView *MainView;
    IBOutlet UIButton * incommingExchangeBtn;
    IBOutlet UIButton * outgoingExchangeBtn;
    IBOutlet UIButton * successExchangeBtn;
    IBOutlet UIButton * failedExchangeBtn;
    UILabel *noitemLbl;
    UIRefreshControl * refreshControl;
    UIView *loadingErrorViewBG;
    NSMutableArray * itemDetailArray;

    //Variable Declaration
    NSMutableArray * myExchangeArray;
    int exchangeType;
}
-(IBAction)incomingExangeTapped:(id) sender;
-(IBAction)outgoingExangeTapped:(id) sender;
-(IBAction)successExangeTapped:(id) sender;
-(IBAction)failedExangeTapped:(id) sender;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, retain) NSString *itemID;
@end
