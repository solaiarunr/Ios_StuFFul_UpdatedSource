//
//  AdvertiseDetails.h
//  HSJoysale
//
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvertiseDetails : UIViewController <IDMPhotoBrowserDelegate>
{
    AppDelegate * delegate;
    UILabel * galleryCountLbl;
}
@property (nonatomic,assign) NSDictionary * adDict;

@end

NS_ASSUME_NONNULL_END
