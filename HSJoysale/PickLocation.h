//
//  PickLocation.h
//  HSJoysale
//
//  Created by HTS-Product on 07/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>

NS_ASSUME_NONNULL_BEGIN
@protocol locationDelegate <NSObject>
- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng;
@end
@interface PickLocation : UIViewController<CLLocationManagerDelegate,UITextFieldDelegate,GMSAutocompleteFetcherDelegate,UITableViewDelegate,UITableViewDataSource,GMSMapViewDelegate>

{
    AppDelegate * delegate;
    GMSMapView *mapView;
    CLLocationManager *locationManager;
    UIImageView * marker;
    UITextField * searchTF;
    GMSAutocompleteFetcher * fetcher;
    NSMutableArray * locationArray;
    UITableView * searchTableView;
    UIView * autoCompleteView;
    UIButton * submitBtn;
    UIButton * cancelBtn;
    UIView * bottomView;
    CGFloat lat;
    CGFloat lng;
    NSString * select_from;
    UILabel * titleLabel;
    BOOL isInitial;
    BOOL isDropDown;
    BOOL isCurrentTap;
    int count;
    CLLocationCoordinate2D current_location;
    CLLocationCoordinate2D location_coordinate;
}

@property (nonatomic,assign) NSString * view_from;
@property (nonatomic, weak) id <locationDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
