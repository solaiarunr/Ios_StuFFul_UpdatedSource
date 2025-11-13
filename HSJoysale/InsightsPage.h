//
//  InsightsPage.h
//  HSJoysale
//
//  Created by HTS-Product on 04/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface InsightsPage : UIViewController
{
    AppDelegate * delegate;

}
@property (nonatomic, strong) NSString *item_id;
@property (nonatomic, strong) NSDictionary *insightDict;
@property (nonatomic) BOOL promoted;

@end

NS_ASSUME_NONNULL_END
