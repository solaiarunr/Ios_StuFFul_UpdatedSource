//
//  AdvertisePage.h
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
// .

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvertisePage : UIViewController
{
    AppDelegate * delegate;
    WKWebView *detailWebView;
    UIImageView * adImgView;
    NSString * bannerInfo;

}
@property (nonatomic,assign) NSDictionary * infoDict;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end

NS_ASSUME_NONNULL_END
