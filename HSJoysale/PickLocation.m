//
//  PickLocation.m
//  HSJoysale
//
//  Created by HTS-Product on 07/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "PickLocation.h"
#import <MapKit/MapKit.h>

@interface PickLocation ()

@end

@implementation PickLocation

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    locationArray = [[NSMutableArray alloc] init];
    isInitial = TRUE;
    isDropDown = FALSE;
    isCurrentTap = FALSE;
    count = 0;
    [self configLocationManager];
    [self configGoogleMap];
    [self configBottomButtons];
    
    //set previous location
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        //appearance
        [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_previous_address"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lat] forKey:@"search_previous_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lng] forKey:@"search_previous_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
    }
}

-(void) viewWillAppear:(BOOL)animated{
    [self.tabBarController.tabBar setHidden:YES];
    [self viewAppearance];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self setNeedsStatusBarAppearanceUpdate];
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    [super viewWillAppear:YES];
}

- (void)viewWillDisappear:(BOOL)animated{
    searchTF.hidden = true;
    bottomView.hidden = true;
}
#pragma mark  appearance

- (void) viewAppearance{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    self.tabBarController.tabBar.layer.zPosition = -1;
}

#pragma mark - Navigation View

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
      titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"change_location"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [searchTF resignFirstResponder];
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"];
        delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"]floatValue];
        delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"]floatValue];
        
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"] forKey:@"search_temp_address"];
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"] forKey:@"search_temp_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"] forKey:@"search_temp_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    [self.navigationController popViewControllerAnimated:NO];
}

#pragma mark config google map

-(void)configGoogleMap{
//    [GMSServices provideAPIKey:GOOGLE_API_KEY];
//    [GMSPlacesClient provideAPIKey:GOOGLE_API_KEY];
    
    [GMSServices provideAPIKey:delegate.googlemapkey];
    [GMSPlacesClient provideAPIKey:delegate.googlemapkey];

    GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:-33.86
                                                            longitude:151.20
                                                                 zoom:16];
    mapView = [GMSMapView mapWithFrame:CGRectZero camera:camera];
    mapView.myLocationEnabled = YES;
    mapView.delegate = self;
    mapView.settings.myLocationButton = true;
    mapView.settings.allowScrollGesturesDuringRotateOrZoom = NO;
    mapView.padding = UIEdgeInsetsMake(0, 0, 55, 0);
    self.view = mapView;
    
    if (is_iPhoneX) {
        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-120, 40, 40)];
    }else{
        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-90, 40, 40)];
    }
    marker.image = [UIImage imageNamed:@"locationGreen.png"];
    marker.contentMode = UIViewContentModeScaleAspectFit;
    [self.view addSubview:marker];
    [self.view bringSubviewToFront:marker];
    [self configSearchField];
}

//config bottom action buttons based on the needs
-(void)configBottomButtons{
    bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0, delegate.windowHeight-70, delegate.windowWidth, 70);
    }else{
        bottomView.frame = CGRectMake(0, delegate.windowHeight-60, delegate.windowWidth, 60);
    }
    bottomView.backgroundColor = whitecolor;
    
    submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [submitBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
    [submitBtn setTitle:[delegate.languageDict objectForKey:@"set_location"] forState:UIControlStateNormal];
    submitBtn.layer.borderWidth = 1;
    submitBtn.layer.borderColor = AppThemeColor.CGColor;
    submitBtn.layer.cornerRadius=4;
    submitBtn.layer.masksToBounds=YES;
    [submitBtn.titleLabel setFont:ButtonFont];
    [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];

    [submitBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [submitBtn setBackgroundColor:AppThemeColor];
    [bottomView addSubview:submitBtn];
    
    cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [cancelBtn setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"remove_location"] forState:UIControlStateNormal];
    cancelBtn.layer.borderWidth = 1;
    cancelBtn.layer.borderColor = AppThemeColor.CGColor;
    cancelBtn.layer.cornerRadius=4;
    [cancelBtn.titleLabel setFont:ButtonFont];
    [cancelBtn setBackgroundColor:whitecolor];
    [cancelBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    cancelBtn.layer.masksToBounds=YES;
    [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];

    [bottomView addSubview:cancelBtn];
    
    if ([self.view_from isEqualToString:@"chat"]) {
        cancelBtn.hidden = true;
        [submitBtn setTitle:[delegate.languageDict objectForKey:@"share_your_location"] forState:UIControlStateNormal];
        titleLabel.text = [delegate.languageDict objectForKey:@"share_location"];
        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
    }else if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"profile"]){
        cancelBtn.hidden = true;
        [submitBtn setTitle:[delegate.languageDict objectForKey:@"set_location"] forState:UIControlStateNormal];
        titleLabel.text = [delegate.languageDict objectForKey:@"change_location"];
        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
    }
    
    [UIApplication.sharedApplication.keyWindow.rootViewController.view addSubview:bottomView];
    [UIApplication.sharedApplication.keyWindow.rootViewController.view bringSubviewToFront:bottomView];
    
}
//config search textfield
-(void)configSearchField{
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,45, 45)];
    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    if (is_iPhoneX) {
        searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 100, delegate.windowWidth-40, 45)];
    }else{
        searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 80, delegate.windowWidth-40, 45)];
    }
    searchTF.backgroundColor = whitecolor;
    searchTF.placeholder = [delegate.languageDict valueForKey:@"search"];
    searchTF.layer.cornerRadius = 5.0f;
    searchTF.clipsToBounds = true;
    searchTF.font = [UIFont fontWithName:appFontRegular size:16];
    searchTF.borderStyle = UITextBorderStyleNone;
    searchTF.clearButtonMode = UITextFieldViewModeWhileEditing;
    searchTF.leftView = searchIconView;
    searchTF.leftViewMode = UITextFieldViewModeAlways;
    searchTF.delegate = self;
 
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    
    [UIApplication.sharedApplication.keyWindow.rootViewController.view addSubview:searchTF];
    [UIApplication.sharedApplication.keyWindow.rootViewController.view bringSubviewToFront:searchTF];
    
    [self autoCompleteView];

}
//config autom complete tableview
-(void)autoCompleteView{
    autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
    autoCompleteView.layer.cornerRadius = 5.0f;
    searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
    searchTableView.delegate = self;
    searchTableView.dataSource = self;
    searchTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    autoCompleteView.hidden = true;
    
    [autoCompleteView addSubview:searchTableView];
    [self.view addSubview:autoCompleteView];
    [self.view bringSubviewToFront:autoCompleteView];
}
//config default location manager
-(void)configLocationManager{
    locationManager = [[CLLocationManager alloc] init];
    locationManager.delegate = self;
    locationManager.distanceFilter = kCLDistanceFilterNone;
    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
    [locationManager startUpdatingLocation];
    if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
        [locationManager requestWhenInUseAuthorization];
}

#pragma mark location manager delegate
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations{
    CLLocation *location = [locations lastObject];
    current_location = location.coordinate;
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) { //check and moved to previous selected location
        if ([delegate.search_address isEqualToString:@"WorldWide"] || [delegate.search_address isEqualToString:@"North Atlantic Ocean"]) {
            [mapView animateToLocation:location.coordinate]; // current location
            location_coordinate = location.coordinate;
        }else{ //previous location
            [mapView animateToLocation:CLLocationCoordinate2DMake(delegate.search_lat, delegate.search_lng)];
            location_coordinate = CLLocationCoordinate2DMake(delegate.search_lat, delegate.search_lng);
        }
    }else if ([self.view_from isEqualToString:@"addproduct"] ) {
        if ([delegate.location_address isEqualToString:@"WorldWide"] || [delegate.location_address isEqualToString:@"North Atlantic Ocean"]) {
            [mapView animateToLocation:location.coordinate]; // current location
            location_coordinate = location.coordinate;
        }else{ //previous location
            [mapView animateToLocation:CLLocationCoordinate2DMake(delegate.location_lat, delegate.location_lng)];
            location_coordinate = CLLocationCoordinate2DMake(delegate.location_lat, delegate.location_lng);
        }
    }else{//current location
        [mapView animateToLocation:location.coordinate];
        location_coordinate = location.coordinate;
    }
    [self configFetcher:location.coordinate];
    [locationManager stopUpdatingLocation];
}

//config auto complete fetcher and session tokens
-(void)configFetcher:(CLLocationCoordinate2D)coordinate{
    //autocomplete fetcher
    GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
    GMSAutocompleteFilter * filter = [[GMSAutocompleteFilter alloc] init];
    GMSCoordinateBounds * bounds = [[GMSCoordinateBounds alloc] initWithCoordinate:coordinate coordinate:coordinate];
    filter.type = kGMSPlacesAutocompleteTypeFilterNoFilter;
    [fetcher provideSessionToken:token];
    fetcher = [[GMSAutocompleteFetcher alloc] initWithBounds:bounds filter:filter];
    fetcher.delegate = self;
}


#pragma autocomplete delegate
- (void)didAutocompleteWithPredictions:(NSArray<GMSAutocompletePrediction *> *)predictions{
    [locationArray removeAllObjects];
    [locationArray addObjectsFromArray:predictions];
    if ([locationArray count]!=0) {
        autoCompleteView.hidden = false;
        [searchTableView reloadData];
    }
}
- (void)didFailAutocompleteWithError:(NSError *)error{
    
}


#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 41;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [locationArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    cell.accessoryType = UITableViewCellAccessoryNone;
    /**** it is show the auto complete location ****/
    GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
    [cell.textLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [cell.textLabel setAttributedText:location.attributedFullText];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [cell.textLabel setTextAlignment:NSTextAlignmentRight];
    }else{
        [cell.textLabel setTextAlignment:NSTextAlignmentLeft];
    }
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    isDropDown = true;
    isInitial = false;
    [searchTF resignFirstResponder];
    select_from = @"autocomplete";
    autoCompleteView.hidden = true;
    GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
    searchTF.attributedText = location.attributedFullText;
    [self getLocationFromAddr:location.attributedFullText.string];
    
}


#pragma mark mapview delegate
- (void)mapView:(GMSMapView *)mapView idleAtCameraPosition:(GMSCameraPosition *)position{
    if (isInitial) {
        [self getAddress:location_coordinate];
    }else{
        if (!isDropDown) {
            CGPoint point = mapView.center;
            CLLocationCoordinate2D coor = [mapView.projection coordinateForPoint:CGPointMake(point.x, point.y)];
            [self getAddress:coor];
        }
    }
}
//my location button tapped
- (BOOL)didTapMyLocationButtonForMapView:(GMSMapView *)mapView{
    isInitial = true;
    isCurrentTap = true;//set current location tap action
    location_coordinate = current_location;
    [mapView animateToLocation:current_location]; // current location
    return true;
}

//mapview will start move
- (void)mapView:(GMSMapView *)mapView willMove:(BOOL)gesture{
    if (!isCurrentTap) {
        count ++;
        if (count == 2) {
            count = 0;
            isInitial = false; // disable initial flag based on the result
        }
    }

}

//submit and return the choosed result to the desire viewcontroller
-(void)submitBtnTapped{

    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
        if ([self.view_from isEqualToString:@"search_home"]) {
            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]floatValue];
            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]floatValue];
            //Fetch updated location Home data result
            [[NSUserDefaults  standardUserDefaults] setValue:@"true" forKey:@"initial_setup_address"];
        }
        if ([self.view_from isEqualToString:@"addproduct"]){
            delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
            delegate.location_lat = lat;
            delegate.location_lng = lng;
        }
        
        [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:lat lng:lng];
        [self.navigationController popViewControllerAnimated:NO];
    }
}
//remove location button
-(void)cancelBtnTapped{
    
    if ([self.view_from isEqualToString:@"search_home"]) {
        delegate.search_address =@"WorldWide";
        delegate.search_lng = 0;
        delegate.search_lat =0;
    }
    
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        [[NSUserDefaults standardUserDefaults] setObject:@"WorldWide" forKey:@"search_temp_address"];
        [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];
    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
        [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:delegate.search_lat lng:delegate.search_lng];
        [self.navigationController popViewControllerAnimated:NO];
    }}


//get full location information from selected address
-(void)getLocationFromAddr:(NSString *)location{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *esc_addr =  [location stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//            NSString *urlString = [NSString stringWithFormat:@"https://maps.google.com/maps/api/geocode/json?sensor=false&address=%@&key=%@", esc_addr,GOOGLE_API_KEY];
            
            NSString *urlString = [NSString stringWithFormat:@"https://maps.google.com/maps/api/geocode/json?sensor=false&address=%@&key=%@", esc_addr,delegate.googlemapkey];

            NSURL *url = [NSURL URLWithString:urlString];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"GET"];
            [urlRequest setURL:url];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                   
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"OK"])
                    {
                        NSMutableArray * resultArray = [[NSMutableArray alloc] init];
                        [resultArray addObjectsFromArray:[responseDictionary valueForKey:@"results"]];
                        
                        NSDictionary * locationDict = [resultArray objectAtIndex:0];
                         lat = [[locationDict valueForKeyPath:@"geometry.location.lat"]floatValue];
                         lng = [[locationDict valueForKeyPath:@"geometry.location.lng"]floatValue];
                        [mapView moveCamera:[GMSCameraUpdate setTarget:CLLocationCoordinate2DMake(lat, lng)]];
                        
                        [[NSUserDefaults standardUserDefaults] setObject:location forKey:@"selected_address"];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        
                        if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
                            [[NSUserDefaults standardUserDefaults] setObject:location forKey:@"search_temp_address"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lat] forKey:@"search_temp_lat"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lng] forKey:@"search_temp_lng"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                        }
                        
                        if ([self.view_from isEqualToString:@"profile"]) {
                            
                            NSString * locality = @"" ;
                            NSString * administrativeArea= @"";
                            NSString * country= @""  ;
                            for (NSDictionary * addrcomponent in [locationDict valueForKey:@"address_components"]) {
                                NSArray * addressType = [addrcomponent objectForKey:@"types"];
                                if ([addressType containsObject:@"locality"]){
                                    locality = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([addressType containsObject:@"administrative_area_level_1"]){
                                    administrativeArea = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([addressType containsObject:@"country"]){
                                    country = [addrcomponent objectForKey:@"long_name"];
                                }
                            }
                            
                            [[NSUserDefaults standardUserDefaults]setObject:locality forKey:@"profile_city"];
                            [[NSUserDefaults standardUserDefaults]setObject:administrativeArea forKey:@"profile_state"];
                            [[NSUserDefaults standardUserDefaults]setObject:country forKey:@"profile_country"];
                            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country] forKey:@"profile_location"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                        }
                        isDropDown = false;
                }
                }
            }];
            [dataTask resume];
        });
    }
}

#pragma get address from location
-(void)getAddress:(CLLocationCoordinate2D )coordinate {
    if (![select_from isEqualToString:@"autocomplete"]) {
    [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
        NSLog(@"reverse geocoding results:");
        if ([[response results] count] != 0) {
            GMSAddress * addressObj = [[response results] firstObject];
            NSLog(@"coordinate.latitude=%f", addressObj.coordinate.latitude);
            NSLog(@"coordinate.longitude=%f", addressObj.coordinate.longitude);
            NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
            NSLog(@"locality=%@", addressObj.locality);
            NSLog(@"subLocality=%@", addressObj.subLocality);
            NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
            NSLog(@"postalCode=%@", addressObj.postalCode);
            NSLog(@"country=%@", addressObj.country);
            NSLog(@"lines=%@", addressObj.lines);
            searchTF.text = [addressObj.lines objectAtIndex:0];
            [[NSUserDefaults standardUserDefaults] setObject:[addressObj.lines objectAtIndex:0] forKey:@"selected_address"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            lat = addressObj.coordinate.latitude;
            lng = addressObj.coordinate.longitude;
            
//            [mapView animateToLocation:coordinate]; // current location

            if ([self.view_from isEqualToString:@"profile"]) {
                [[NSUserDefaults standardUserDefaults]setObject:addressObj.locality forKey:@"profile_city"];
                [[NSUserDefaults standardUserDefaults]setObject:addressObj.administrativeArea forKey:@"profile_state"];
                [[NSUserDefaults standardUserDefaults]setObject:addressObj.country forKey:@"profile_country"];
                [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",addressObj.locality,addressObj.administrativeArea,addressObj.country] forKey:@"profile_location"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }

            if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
                [[NSUserDefaults standardUserDefaults] setObject:[addressObj.lines objectAtIndex:0] forKey:@"search_temp_address"];
                [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lat] forKey:@"search_temp_lat"];
                [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lng] forKey:@"search_temp_lng"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
        }
        

    }];
    }
    select_from = @"normal";


}

#pragma mark - textfield delegate
- (void)textFieldDidBeginEditing:(UITextField *)textField{
    GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
    [fetcher provideSessionToken:token];
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    return true;
}
- (BOOL)textFieldShouldClear:(UITextField *)textField{
    autoCompleteView.hidden = true;
    return true;
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    NSString * searchStr = [NSString  stringWithFormat:@"%@%@",textField.text,string];
    [fetcher sourceTextHasChanged:searchStr];
    return true;
}

@end
