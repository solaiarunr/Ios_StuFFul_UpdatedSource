//
//  AdvanceSearchPage.m
//  HSJoysale
//
//  Created by BTMANI on 17/12/14.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Home page filter
 */

#import "AdvanceSearchPage.h"
#import "AppDelegate.h"
#import "NYSliderPopover.h"
#import "FilterSubcategory.h"
#import "PickLocation.h"
#import "AddproductCategory.h"
#import "ParentFilterPage.h"
#import "AddproductCondition.h"


@interface AdvanceSearchPage () <TTRangeSliderDelegate,locationDelegate>


@property (nonatomic, strong) IBOutlet NYSliderPopover *slider;
- (IBAction)sliderValueChanged:(id)sender;

@end

@implementation AdvanceSearchPage
@synthesize slider;

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //initialization
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
       gradientLayer.frame = self.navigationController.navigationBar.bounds;
       gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor,
                                 (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor ];
       gradientLayer.startPoint = CGPointMake(0.0, 0.5);
       gradientLayer.endPoint = CGPointMake(1.0, 0.5);
       UIGraphicsBeginImageContext(gradientLayer.bounds.size);
       [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
       UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
       UIGraphicsEndImageContext();
       //     [self.navigationController.navigationBar setBottomBorderColor:AppThemeColor height:0.7];
       [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //appearance
    [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_temp_address"];
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lat] forKey:@"search_temp_lat"];
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lng] forKey:@"search_temp_lng"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];

    //UI frame
    homeimg = [[UIImageView alloc] init];
    designimg = [[UIImageView alloc] init];
    mileimg = [[UIImageView alloc] init];
    milelable = [[UILabel alloc] init];
    minPrice = [[UILabel alloc]init];
    maxPrice = [[UILabel alloc]init];
    if (is_iPhoneX) {
        FilterView = [[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-160,delegate.windowWidth, 80)];
        SaveFilter.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);

    }else{
        FilterView = [[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-125,delegate.windowWidth, 60)];
    }
    //functionality
    NSLog(@"check Home SearchARRAY -> %@",delegate.HomeSearchArray);
    
    //Copy Main data to temp array
    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchArray objectAtIndex:0]];//latitude
    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchArray objectAtIndex:1]];//longitude
    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchArray objectAtIndex:2]];//address
    
//    if (![[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""])
//    {
//        NSArray *DistanceArr = [[delegate.HomeSearchArray objectAtIndex:3] componentsSeparatedByString:@" "];
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[DistanceArr objectAtIndex:1]];
//    }
//    else
//    {
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:DistanceArr.lastObject];
//    }
    
    //adding
    if (![[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""])
    {
        NSArray *DistanceArr = [[delegate.HomeSearchArray objectAtIndex:3] componentsSeparatedByString:@" "];
        if(DistanceArr.count > 1) {
            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[DistanceArr objectAtIndex:1]];
        }
        else {
            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:DistanceArr.lastObject];
        }
    }
    else
    {
        [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];
    }

   
    //distance
    [delegate.HomeSearchtempArray replaceObjectAtIndex:4 withObject:[delegate.HomeSearchArray objectAtIndex:4]];//postwithin
    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchArray objectAtIndex:5]];//sortby
    [delegate.HomeSearchtempArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchArray objectAtIndex:9]];
    [delegate.HomeDictForCatIDtemp removeAllObjects];
    delegate.HomeDictForCatIDtemp = [delegate.HomeDictForCatID mutableCopy];
    
    //properties
    
    
    [advanceSearchPageTabel setBackgroundColor:BackGroundColor];
    if (is_iPhoneX) {
        [advanceSearchPageTabel setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-155)];
    }else{
        [advanceSearchPageTabel setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-120)];
    }    [advanceSearchPageTabel setTag:101];
    
    postwithinArray = [[NSMutableArray alloc] init];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last24h"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last7d"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last30d"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"allproducts"]];
    
    shortbyArray = [[NSMutableArray alloc] init];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"popular"]];
    if (delegate.promotionModuleFlag) {
        [shortbyArray addObject:[delegate.languageDict objectForKey:@"urgent"]];
    }
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"hightolow"]];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"lowtohigh"]];
    
    [SaveFilter setFrame:CGRectMake(5, 10, (delegate.windowWidth)-10, 40)];
    SaveFilter.layer.cornerRadius=4;
    SaveFilter.layer.masksToBounds=YES;
    [SaveFilter setTitle:[delegate.languageDict objectForKey:@"save"] forState:UIControlStateNormal];
    [SaveFilter.titleLabel setAdjustsFontSizeToFitWidth:YES];

    [SaveFilter setBackgroundColor:AppThemeColor];
    [FilterView setBackgroundColor:whitecolor];
    [SaveFilter.titleLabel setFont:ButtonFont];
    [FilterView.layer setBorderWidth:1];
    [FilterView.layer setBorderColor:BackGroundColor.CGColor];
    FilterView.layer.masksToBounds = NO;
    [FilterView addSubview:SaveFilter];
    [self.view addSubview:FilterView];
    if ([[delegate.HomeSearchtempArray objectAtIndex:6]isEqualToString:@""])
    {
        minimumPrice = 0;
        maximumPrice = 5000;
    }
    else
    {
        NSArray *arr = [[delegate.HomeSearchtempArray objectAtIndex:6] componentsSeparatedByString:@"-"];
        minimumPrice = [[arr objectAtIndex:0]intValue];
        maximumPrice = [[arr objectAtIndex:1]intValue];
    }
    
    //Function call
    [self barButtonFunction];
    [self categoryDataParing];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma  mark viewwillappear

-(void)viewWillAppear:(BOOL)animated{
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
       gradientLayer.frame = self.navigationController.navigationBar.bounds;
       gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor,
                                 (__bridge id)[UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:1.0].CGColor ];
       gradientLayer.startPoint = CGPointMake(0.0, 0.5);
       gradientLayer.endPoint = CGPointMake(1.0, 0.5);
       UIGraphicsBeginImageContext(gradientLayer.bounds.size);
       [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
       UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
       UIGraphicsEndImageContext();
       //     [self.navigationController.navigationBar setBottomBorderColor:AppThemeColor height:0.7];
       [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];

    [self setNeedsStatusBarAppearanceUpdate];
    

    [self viewAppearance];
    [self defaultDataParsing];
    self.edgesForExtendedLayout = UIRectEdgeBottom;

    [advanceSearchPageTabel reloadData];
    [super viewWillAppear:YES];
    
    
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}

#pragma mark  appearance

- (void) viewAppearance
{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
//    self.tabBarController.tabBar.layer.zPosition = -1;

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
}

#pragma  mark - Navigation bar button function

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

          bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

          bottomBorder.backgroundColor = navbor.CGColor;
            [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [closeBtn setBackgroundColor:[UIColor clearColor]];
    [closeBtn setTag:1000];
    [closeBtn setFrame:CGRectMake(15+[HSUtility adjustablePadding],2,60,40)];
    closeBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    closeBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [closeBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font=[UIFont fontWithName:appFontRegular size:16];
    [closeBtn addTarget:self action:@selector(addcloseBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:closeBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"filter"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontBold size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    UIButton *doneButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [doneButton setBackgroundColor:[UIColor clearColor]];
    [doneButton setTag:1000];
    [doneButton setFrame:CGRectMake(delegate.windowWidth-59+[HSUtility adjustablePadding],2,60,40)];
    doneButton.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [doneButton setTitle:[delegate.languageDict objectForKey:@"reset"] forState:UIControlStateNormal];
    [doneButton.titleLabel setAdjustsFontSizeToFitWidth:YES];

    [doneButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    doneButton.titleLabel.font=[UIFont fontWithName:appFontRegular size:16];
    doneButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [doneButton addTarget:self action:@selector(adddoneBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:doneButton];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}


#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    //101 for main table view
    if(tableView.tag==101){
        return 8;
    }
    else{ // AutoSuggesstion Tableview
        return 1;
    }
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    
    if(indexPath.section==0){
        return 60; //Change LocationHeight
    }
    if(indexPath.section==1){
        return 100; //Change Slider for Distance
    }
    if(indexPath.section==2){
        return 85; //Change Slider for Distance
    }
    if(indexPath.section==3){
        return 60; //category Height with bottom Space

    }
    if(indexPath.section==5){
        return 60; //product condition with bottom Space
        
    }
    if (indexPath.section == 4) {
        if ([[delegate.HomeSearchArray objectAtIndex:10]count] != 0) {
            NSDictionary * filterDict = [[delegate.HomeSearchArray objectAtIndex:10]objectAtIndex:indexPath.row];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            CGFloat height;
            if ([filter_type isEqualToString:@"range"]) {
                height = 120.0;
            }else{
                height = 55.0;
            }
            
            if([[delegate.HomeSearchArray objectAtIndex:10]count]-1==indexPath.row){
                  return height+5; //category Height with bottom Space
             }else{
                 return height; //category Height
             }
        }
        return 0;
    }
    if(indexPath.section==6){
        if([postwithinArray count]-1==indexPath.row){
            return 60; //postwithin Height with bottom Space
        }else{
            return 51; //postwithin Height
        }
    }
    if(indexPath.section==7){
        if([shortbyArray count]-1==indexPath.row){
            return 60; //shortby Height with bottom Space
        }else{
            return 51; //shortby Height
        }
    }
    else
    {
        return 0;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
        return 1;
    }
    if(section==1){
        return 1;
    }
    if(section==2){
        return 1;
    }
    if(section==3){
//        return [[delegate.getcategoryDict objectForKey:@"category"] count];
        return 1;

    }
    if(section==5){
        if ([[delegate.HomeSearchArray objectAtIndex:15]isEqualToString:@"true"]) {
            return 1;
        }
        return 0;
    }
    if(section==4){
        if ([[delegate.HomeSearchArray objectAtIndex:10]count] != 0) {
            return [[delegate.HomeSearchArray objectAtIndex:10]count];
        }
        return 0;
    }
    if(section==6){
        return [postwithinArray count];
    }
    if(section==7){
        return [shortbyArray count];
    }
    return 0;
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
    cell.selectionStyle = UITableViewCellEditingStyleNone;
    {
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:whitecolor];
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:BackGroundColor];
        if(indexPath.section==0){
            if (indexPath.row==0)
            {
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                UILabel * changelocationLbl = [[[UILabel alloc]init]autorelease];
                if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@""])
                {
                    [changelocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
                }
                else if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
                    [changelocationLbl setText:[delegate.languageDict valueForKey:@"WorldWide"]];
                }else{
                    [changelocationLbl setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];
                }
                [changelocationLbl setFrame:CGRectMake(10,0,delegate.windowWidth-50,50)];
                [changelocationLbl setTextColor:headercolor];
                [changelocationLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
                [contentview addSubview:changelocationLbl];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
                UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
                [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
                [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
                [contentview addSubview:arrowImg];
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    //[milelable setFrame:CGRectMake(25, 10, 60, 20)];
                    [changelocationLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                    [changelocationLbl setTextAlignment:NSTextAlignmentRight];
                    [arrowImg setFrame:CGRectMake(10, 15, 15, 20)];
                    [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                }
            }
        }
        else if(indexPath.section==1){
            if(indexPath.row==0){
                cell.accessoryType = UITableViewCellAccessoryNone;
                
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,100)];
                mileimg.layer.cornerRadius=12.5;
                mileimg.layer.masksToBounds=YES;
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [mileimg setFrame:CGRectMake(50,20, 65, 25)];
                }else{
                    [mileimg setFrame:CGRectMake(50,20, 50, 25)];

                }
                [contentview addSubview:mileimg];
                
                milelable.layer.cornerRadius=10;
                milelable.layer.masksToBounds=YES;
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [milelable setFrame:CGRectMake(25, 10, 65, 20)];
                }else{
                    [milelable setFrame:CGRectMake(25, 10, 50, 20)];
                }
                [milelable setTextAlignment:NSTextAlignmentCenter];
                [milelable setBackgroundColor:headercolor];
                [milelable setTextColor:whitecolor];
                [milelable setFont:[UIFont fontWithName:appFontRegular size:12]];
                [contentview addSubview:milelable];
                
                [homeimg setFrame:CGRectMake(10, 40, 30, 30)];
                [contentview addSubview:homeimg];
                
                slider.minimumValue = 0.0;
                
                slider.maximumValue = [[delegate.addcategoryFilterDict objectForKey:@"distance"] floatValue];
                slider.continuous = YES;
                [slider setFrame:CGRectMake(50, 30, delegate.windowWidth-100, 50)];
                [slider setMinimumTrackTintColor:AppThemeColor];
                [slider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
                [contentview addSubview:slider];
                
                if([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
//                    [slider setEnabled:false];
                    slider.value= 0.0;
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];//distance
                    
                    
                }
                else if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:3]] isEqualToString:@""] || [NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:3]] == nil){
                    
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[delegate.addcategoryFilterDict objectForKey:@"distance"]];
                    
                }
                slider.value = [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];

                [designimg setFrame:CGRectMake(delegate.windowWidth-40, 40, 30, 30)];
                [contentview addSubview:designimg];
                
                if(slider.value<1){
                    [mileimg setImage:[UIImage imageNamed:@"mileimgDisable.png"]];
                    [milelable setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Not set"]]];
                    [milelable setBackgroundColor:graycolor];
                    [milelable setAdjustsFontSizeToFitWidth:YES];

                    [homeimg setImage:[UIImage imageNamed:@"filterHomeDisable.png"]];
                    [designimg setImage:[UIImage imageNamed:@"filterdesignationDisable.png"]];
                }
                else{
                    [mileimg setImage:[UIImage imageNamed:@"mileimg.png"]];
                    [milelable setBackgroundColor:headercolor];
                    [milelable setText:[NSString stringWithFormat:@"%.0f %@",slider.value,[delegate.addcategoryFilterDict objectForKey:@"search_type"]]];
                    
                    [homeimg setImage:[UIImage imageNamed:@"filterHome.png"]];
                    [designimg setImage:[UIImage imageNamed:@"filterdesignation.png"]];
                }
                
                [self updatePopoverFrame:slider.value];

                [lineviewbottom setFrame:CGRectMake(0,90,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [milelable  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [homeimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [mileimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [designimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
//                    [slider  setTransform:CGAffineTransformMakeScale(-1, 1)];

//                    [mileimg setTextAlignment:NSTextAlignmentLeft];
//                    [minPrice setTextAlignment:NSTextAlignmentRight];

                }
            }
        }
        else if (indexPath.section==2)
        {
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,75)];
            
            TTRangeSlider *priceSlider = [[TTRangeSlider alloc]init];
            [priceSlider setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 40)];
            priceSlider.minValue = 0;
            priceSlider.maxValue = 5000;
            priceSlider.handleDiameter=24;
            //    priceSlider.tintColorDidChange=Whitecolor;
            priceSlider.tintColor=chatBgColor;
            [priceSlider setLineHeight:2];
            priceSlider.tintColorBetweenHandles =AppThemeColor;
            priceSlider.handleBorderColor=LightTextColor;
            priceSlider.handleBorderWidth=0.2;
            priceSlider.handleColor=whitecolor;
            priceSlider.selectedMinimum = minimumPrice;
            priceSlider.selectedMaximum = maximumPrice;

           
            priceSlider.hideLabels = YES;
            //    priceSlider.tintColor = colorPrimary;
            //    priceSlider.handleColor = colorPrimary;
            [priceSlider addTarget:self action:@selector(logControlEvent:) forControlEvents:UIControlEventValueChanged];
            
            [minPrice setFrame:CGRectMake(20, 53, 100, 15)];
            [maxPrice setFrame:CGRectMake(delegate.windowWidth-120, 53, 100, 15)];
            [maxPrice setTextAlignment:NSTextAlignmentRight];
            [minPrice setFont:[UIFont fontWithName:appFontRegular size:15]];
            [maxPrice setFont:[UIFont fontWithName:appFontRegular size:15]];
            [minPrice setTextColor:AppThemeColor];
            [maxPrice setTextColor:AppThemeColor];
            [minPrice setText:[NSString stringWithFormat:@"%d",minimumPrice]];
            [maxPrice setText:[NSString stringWithFormat:@"%d",maximumPrice]];
            if ([maxPrice.text isEqualToString:@"5000"]) {
                [maxPrice setText:@"5000+"];
            }
            [contentview addSubview:minPrice];
            [contentview addSubview:maxPrice];
            
            [contentview addSubview:priceSlider];
            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [maxPrice  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [minPrice  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [maxPrice setTextAlignment:NSTextAlignmentLeft];
                [minPrice setTextAlignment:NSTextAlignmentRight];


            }
            
        }else if(indexPath.section==3){
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * categoryLbl = [[[UILabel alloc]init]autorelease];
            [categoryLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:6]] isEqualToString:@""]) {
                [categoryLbl setText:[delegate.languageDict valueForKey:@"all_category"]];
            }else{
                /*for(int i=0;i<[[delegate.getcategoryDict objectForKey:@"category"] count];i++){
                    NSString * selectedCat = [NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:6]];
                    NSString * allCat = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]];
                    if ([selectedCat isEqualToString:allCat]) {
                        [categoryLbl setText:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_name"]];
                        break;
                    }
                } */
                if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:7]] isEqualToString:@""]) {
                    [categoryLbl setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:13]]];
                }else{
                    [categoryLbl setText:[NSString stringWithFormat:@"%@ • %@",[delegate.HomeSearchArray objectAtIndex:13],[delegate.HomeSearchArray objectAtIndex:14]]];
                }
            }
            [categoryLbl setTextColor:headercolor];
            [categoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:categoryLbl];
          
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [checkiconimg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentview addSubview:checkiconimg];

            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [categoryLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [categoryLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 15, 20)];
                    [checkiconimg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                    [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            }
        }else if(indexPath.section==5){
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * categoryLbl = [[[UILabel alloc]init]autorelease];
            [categoryLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:15]] isEqualToString:@"true"]) {
                if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:16]] isEqualToString:@""]) {
                    [categoryLbl setText:[delegate.languageDict valueForKey:@"itemcondition"]];
                }else{
                    [categoryLbl setText:[delegate.HomeSearchArray objectAtIndex:16]];
                }
            }
            [categoryLbl setTextColor:headercolor];
            [categoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:categoryLbl];
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [checkiconimg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentview addSubview:checkiconimg];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [categoryLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [categoryLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 15, 20)];
                [checkiconimg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            }
        }
        else if(indexPath.section==4){
            NSDictionary * filterDict = [[delegate.HomeSearchArray objectAtIndex:10]objectAtIndex:indexPath.row];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            
            if ([filter_type isEqualToString:@"range"]) {
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,115)];

                UILabel * titleLbl = [[[UILabel alloc] init] autorelease];
                [titleLbl setFrame:CGRectMake(10, 5, delegate.windowWidth-20, 30)];
                [titleLbl setTextAlignment:NSTextAlignmentLeft];
                [titleLbl setText:[filterDict objectForKey:@"parent_label"]];
                [titleLbl setTextColor:headercolor];
                [titleLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                [contentview addSubview:titleLbl];
                
                cell.accessoryType = UITableViewCellAccessoryNone;
                
                int rangeMinValue = [[filterDict valueForKey:@"min_value"]intValue];
                int rangeMaxValue = [[filterDict valueForKey:@"max_value"]intValue];

                TTRangeSlider * rangeSlider = [[TTRangeSlider alloc]init];
                [rangeSlider setFrame:CGRectMake(20, 35, delegate.windowWidth-40, 40)];
                rangeSlider.minValue = rangeMinValue;
                rangeSlider.maxValue = rangeMaxValue;
                rangeSlider.handleDiameter=24;
                rangeSlider.tintColor=chatBgColor;
                [rangeSlider setLineHeight:2];
                rangeSlider.tintColorBetweenHandles =AppThemeColor;
                rangeSlider.handleBorderColor=LightTextColor;
                rangeSlider.handleBorderWidth=0.2;
                rangeSlider.handleColor=whitecolor;
                rangeSlider.selectedMinimum = [[filterDict valueForKey:@"sel_min_value"]intValue];
                rangeSlider.selectedMaximum = [[filterDict valueForKey:@"sel_max_value"]intValue];
                rangeSlider.tag = indexPath.row;
                rangeSlider.hideLabels = YES;
                rangeSlider.delegate = self;
                [rangeSlider addTarget:self action:@selector(rangeSliderEvent:) forControlEvents:UIControlEventValueChanged];
                
                UILabel * rangeMinLbl = [[UILabel alloc] init];
                UILabel * rangeMaxLbl = [[UILabel alloc] init];

                rangeMinLbl.tag = 10000+indexPath.row;
                rangeMaxLbl.tag = 20000+indexPath.row;

                [rangeMinLbl setFrame:CGRectMake(20, 83, 100, 15)];
                [rangeMaxLbl setFrame:CGRectMake(delegate.windowWidth-120, 83, 100, 15)];
                [rangeMaxLbl setTextAlignment:NSTextAlignmentRight];
                [rangeMinLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [rangeMaxLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [rangeMinLbl setTextColor:AppThemeColor];
                [rangeMaxLbl setTextColor:AppThemeColor];
                [rangeMinLbl setText:[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_min_value"]]];
                [rangeMaxLbl setText:[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]]];
                [contentview addSubview:rangeMinLbl];
                [contentview addSubview:rangeMaxLbl];
                [contentview addSubview:rangeSlider];
                
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [titleLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMinLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMaxLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMaxLbl setTextAlignment:NSTextAlignmentLeft];
                    [rangeMinLbl setTextAlignment:NSTextAlignmentRight];
                    [titleLbl setTextAlignment:NSTextAlignmentRight];
                }
                
            }else{
                
                UILabel * titleLbl = [[[UILabel alloc] init] autorelease];
                [titleLbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 50)];
                [titleLbl setText:[filterDict objectForKey:@"parent_label"]];
                [titleLbl setTextColor:headercolor];
                [titleLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                [contentview addSubview:titleLbl];
                
                
                UILabel * detailsLbl = [[[UILabel alloc] init] autorelease];
                [detailsLbl setFrame:CGRectMake((delegate.windowWidth/2)-50, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                [detailsLbl setNumberOfLines:2];
                BOOL isEmpty = true;
                if([[NSString stringWithFormat:@"%@",[filterDict objectForKey:@"child_label"]] isEqualToString:@""]){
                    isEmpty = true;
                }else{
                    isEmpty = false;
                }
                if(isEmpty){
                    [detailsLbl setText:@""];
                    [detailsLbl setTextColor:Placeholdercolor];
                    [detailsLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                }else{
                    [detailsLbl setText:[filterDict objectForKey:@"child_label"]];
                    [detailsLbl setTextColor:headercolor];
                    [detailsLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                }
                [detailsLbl setTextAlignment:NSTextAlignmentRight];
                [detailsLbl setBackgroundColor:clearcolor];
                [contentview addSubview:detailsLbl];
                
                UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
                [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, titleLbl.frame.origin.y+15, 20, 20)];
                [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
                [contentview addSubview:dropdwnImg];
                
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [detailsLbl setFrame:CGRectMake(35, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                    [titleLbl setTextAlignment:NSTextAlignmentRight];
                    [detailsLbl setTextAlignment:NSTextAlignmentLeft];
                    [titleLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, 0, (delegate.windowWidth/2), 50)];
                    [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                    [dropdwnImg setFrame:CGRectMake(10, titleLbl.frame.origin.y+15, 15, 20)];

                }
                
                UIButton *filterBtn = [[[UIButton alloc] init] autorelease];
                [filterBtn setFrame:CGRectMake(0, titleLbl.frame.origin.y, delegate.windowWidth , 50)];
                filterBtn.tag = indexPath.row;
                [filterBtn addTarget:self action:@selector(redirectToFilter:) forControlEvents:UIControlEventTouchUpInside];
                [contentview addSubview:filterBtn];
            }
        }
        else if(indexPath.section==6){
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * postwithinLbl = [[[UILabel alloc]init]autorelease];
            [postwithinLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            [postwithinLbl setText:[postwithinArray objectAtIndex:indexPath.row]];
            [postwithinLbl setTextColor:headercolor];
            [postwithinLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:postwithinLbl];
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            
            if([[delegate.HomeSearchtempArray objectAtIndex:4] isEqualToString:[postwithinArray objectAtIndex:indexPath.row]]){
                [postwithinLbl setTextColor:AppThemeColor];
                [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                [contentview addSubview:checkiconimg];
            }
            if([postwithinArray count]-1==indexPath.row){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
            }else{
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,51)];
                [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth-20,1)];
                [contentview addSubview:lineviewbottom];
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [postwithinLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [postwithinLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
            }

        }
        else if(indexPath.section==7){
            UILabel * postwithinLbl = [[[UILabel alloc]init]autorelease];
            [postwithinLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            [postwithinLbl setText:[shortbyArray objectAtIndex:indexPath.row]];
            [postwithinLbl setTextColor:headercolor];
            [postwithinLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:postwithinLbl];
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            
            if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:[shortbyArray objectAtIndex:indexPath.row]]){
                [postwithinLbl setTextColor:AppThemeColor];
                [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                [contentview addSubview:checkiconimg];
            }
            if([shortbyArray count]-1==indexPath.row){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
            }else{
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,51)];
                [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth-20,1)];
                [contentview addSubview:lineviewbottom];
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [postwithinLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [postwithinLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
            }

        }
        
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
    }
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.section==0){
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        // If the status is denied or only granted for when in use, display an alert
        if (status == kCLAuthorizationStatusDenied) {
            NSString *title;
            title = [delegate.languageDict valueForKey:@"alert"];
            NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:title
                                         message:message
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:@"Settings"
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                            [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                                            
                                        }];
            [alert addAction:yesButton];
            
            UIAlertAction* noButton = [UIAlertAction
                                       actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                       style:UIAlertActionStyleDefault
                                       handler:^(UIAlertAction * action) {
                                           //Handle no, thanks button
                                       }];
            [alert addAction:noButton];
            
            [self.navigationController presentViewController:alert animated:true completion:nil];
            
        }else{
        PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
        pageObj.view_from = @"search";
        pageObj.delegate = self;
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
        }
        
    }else if(indexPath.section==3){

        AddproductCategory * AddproductCategoryObj = [[AddproductCategory alloc] initWithNibName:@"AddproductCategory" bundle:nil];
        [AddproductCategoryObj setViewType:@"search"];
        [self.navigationController pushViewController:AddproductCategoryObj animated:NO];
    }else if(indexPath.section==5){
        [self.view endEditing:YES];
        AddproductCondition * AddproductConditionObj = [[AddproductCondition alloc] initWithNibName:@"AddproductCondition" bundle:nil];
        [AddproductConditionObj setViewType:@"filter"];
        [self.navigationController pushViewController:AddproductConditionObj animated:NO];
        [AddproductConditionObj release];
    }else if(indexPath.section==6){
        [delegate.HomeSearchtempArray replaceObjectAtIndex:4
                                                withObject:[postwithinArray objectAtIndex:indexPath.row]];
        [advanceSearchPageTabel reloadData];
    }else if(indexPath.section==7){
        [delegate.HomeSearchtempArray replaceObjectAtIndex:5
                                                withObject:[shortbyArray objectAtIndex:indexPath.row]];
        [advanceSearchPageTabel reloadData];
    }
    if (indexPath.row==1)
    {
    }
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setFrame:CGRectMake(0,0,320,0)];
    
    [view setBackgroundColor:whitecolor];
    if(tableView.tag==101){
        [view setFrame:CGRectMake(0,0,delegate.windowWidth,40)];
        UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
        headerLabel.backgroundColor = whitecolor;
        [headerLabel setFont:[UIFont fontWithName:appFontBold size:17]];
        [headerLabel setFrame:CGRectMake(10,0,delegate.windowWidth-20,40)];
        [headerLabel setTextColor:filterHeadercolor];
        UIView * lineview = [[[UIView alloc]init]autorelease];
        [lineview setFrame:CGRectMake(10,39,delegate.windowWidth-20,0.7)];
        [lineview setBackgroundColor:lineviewColor];
        if(section==0){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"location"] uppercaseString]];
        }if(section==1){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Distance"]];
        }if(section==2){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Price"]];
        }if(section==3){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Categories"]];
        }if(section==5){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"itemcondition"]uppercaseString]];
        }if(section==4){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"advance_search"]uppercaseString]];
        }if(section==6){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Posted_within"]];
        }if(section==7){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Sort_by"]];
        }
        [view addSubview:headerLabel];
        [view addSubview:lineview];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [headerLabel setTextAlignment:NSTextAlignmentRight];
        }
    }
    return view;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if(section==5){
        if ([[delegate.HomeSearchArray objectAtIndex:15]isEqualToString:@"true"]) {
            return 40;
        }
        return 0;
    }
    if(section==4){
        if ([[delegate.HomeSearchArray objectAtIndex:10]count] != 0) {
            return 40;
        }
        return 0;
    }
    return 40;

}

- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
        [advanceSearchPageTabel reloadData];
}

#pragma mark  redirect to filter
-(void) redirectToFilter:(id)sender
{
    [self.view endEditing:YES];
    int index = (int)[sender tag];
    NSDictionary * filterDict = [[delegate.HomeSearchArray objectAtIndex:11]objectAtIndex:index];
    NSLog(@"filter %@",filterDict);
    ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
    [filterObj setFilterDict:filterDict];
    [filterObj setSelectedIndex:index];
    [filterObj setViewType:@"search"];
    [self.navigationController pushViewController:filterObj animated:NO];
    
}

#pragma mark - ButtonAction
/**** To close the advance search page ****/
-(void)addcloseBtnClicked
{
    delegate.advancesearchFlag = NO;
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController popViewControllerAnimated:YES];
}

/**** Add close to close the navigation  ****/

-(void)adddoneBtnClicked
{
    //reset location
    delegate.search_address = @"WorldWide";
    delegate.search_lat = 0;
    delegate.search_lng = 0;
    
    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:@"WorldWide"];

    [[NSUserDefaults standardUserDefaults]setObject:delegate.HomeSearchtempArray forKey:@"choosedDataArray"];

    
    
    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchArray objectAtIndex:0]];//latitude
    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchArray objectAtIndex:1]];//longitude
    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchArray objectAtIndex:2]];//address
    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];//distance
    [delegate.HomeSearchtempArray replaceObjectAtIndex:4 withObject:@""];//postwithin
    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:@""];//sortby
    [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:6 withObject:@""];
    NSMutableArray * emptyArray = [[NSMutableArray alloc] init];
    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:emptyArray];
    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:emptyArray];

    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];

    [delegate.HomeDictForCatIDtemp removeAllObjects];
    minimumPrice = 0;
    maximumPrice = 5000;
    [advanceSearchPageTabel reloadData];
    
    
    [self saveBtnAction:@"reset"];

}
//Save button Tapped
- (IBAction)saveBtnTapped:(id)sender
{
   
    [self saveBtnAction:@"submit"];
}

-(void)saveBtnAction:(NSString * )type{
    [self.view endEditing:YES];
    NSLog(@"%@",[delegate.HomeSearchArray objectAtIndex:4]);
    if ([type isEqualToString:@"submit"]) {
    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchtempArray objectAtIndex:0]];
    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchtempArray objectAtIndex:1]];
    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchtempArray objectAtIndex:2]];
    
    delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
    delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]floatValue];
    delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]floatValue];
        //Fetch updated location Home data result
        [[NSUserDefaults  standardUserDefaults] setValue:@"true" forKey:@"initial_setup_address"];
    }

    [HSUtility processFilterArray];
    
    if (![[delegate.HomeSearchtempArray objectAtIndex:3]isEqualToString:@""]&&[[delegate.HomeSearchtempArray objectAtIndex:3]intValue]!=0){
        NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[delegate.HomeSearchtempArray objectAtIndex:3],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
    }
    else{
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
    }
    if (minimumPrice!=0||maximumPrice!=5000)
    {
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%d-%d",minimumPrice,maximumPrice]];
    }else{
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
    }
//     [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[delegate.HomeSearchtempArray objectAtIndex:3]];
    [delegate.HomeSearchArray replaceObjectAtIndex:4 withObject:[delegate.HomeSearchtempArray objectAtIndex:4]];
    [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchtempArray objectAtIndex:5]];
    [delegate.HomeDictForCatID removeAllObjects];
    delegate.HomeDictForCatID = [delegate.HomeDictForCatIDtemp mutableCopy];
    NSLog(@"final");
    
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController popViewControllerAnimated:YES];
}



#pragma mark - slider distance trigger to display values

- (IBAction)sliderValueChanged:(id)sender
{
    NSLog(@"tragged");
        if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"])
        {
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                         message:@"Please Select Location"
                                         preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                        }];
            
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
            
            [slider setValue:0];
            return;
        }
    [self updateSliderPopoverText];
    if(slider.value<1){
        [mileimg setImage:[UIImage imageNamed:@"mileimgDisable.png"]];
        [milelable setBackgroundColor:graycolor];
        [milelable setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Not set"]]];
        [homeimg setImage:[UIImage imageNamed:@"filterHomeDisable.png"]];
        [designimg setImage:[UIImage imageNamed:@"filterdesignationDisable.png"]];
    }
    else{
        [mileimg setImage:[UIImage imageNamed:@"mileimg.png"]];
        [milelable setBackgroundColor:headercolor];
        [milelable setText:[NSString stringWithFormat:@"%.0f %@",slider.value,[delegate.addcategoryFilterDict objectForKey:@"search_type"]]];
        [homeimg setImage:[UIImage imageNamed:@"filterHome.png"]];
        [designimg setImage:[UIImage imageNamed:@"filterdesignation.png"]];
    }
    [self updatePopoverFrame:slider.value];
}

- (void)updatePopoverFrame:(float) values
{
    //Inspired in Collin Ruffenach's ELCSlider https://github.com/elc/ELCSlider/blob/master/ELCSlider/ELCSlider.m#L53
    
    CGFloat minimum =  0;
    CGFloat maximum = [[delegate.addcategoryFilterDict objectForKey:@"distance"] floatValue];
    CGFloat value = values;
    
    if (minimum < 0.0) {
        
        value = values - minimum;
        maximum = maximum - minimum;
        minimum = 0.0;
    }
    
    CGFloat x = slider.frame.origin.x;
    CGFloat maxMin = (maximum + minimum) / 2.0;
    
    x += (((value - minimum) / (maximum - minimum)) * slider.frame.size.width) - (mileimg.frame.size.width / 2.0);
    
    if (value > maxMin) {
        
        value = (value - maxMin) + (minimum * 1.0);
        value = value / maxMin;
        value = value * 15.0;
        
        
        x = x - value;
        
    } else {
        
        value = (maxMin - value) + (minimum * 1.0);
        value = value / maxMin;
        value = value * 15.0;

        x = x + value;
    }
    
    CGRect popoverRect = mileimg.frame;
    popoverRect.origin.x = x;
    popoverRect.origin.y = slider.frame.origin.y -20;
    
    mileimg.frame = popoverRect;
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [milelable setFrame:CGRectMake(popoverRect.origin.x,popoverRect.origin.y,65,20)];
    }else{
        [milelable setFrame:CGRectMake(popoverRect.origin.x,popoverRect.origin.y,50,20)];
    }
}

- (void)updateSliderPopoverText
{
    self.slider.popover.textLabel.text = [NSString stringWithFormat:@"  %.0f KM %@", self.slider.value,@"  "];
    [self.view bringSubviewToFront:self.slider.popover.textLabel];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%.0f", self.slider.value]];
//    [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%.0f", self.slider.value] forKey:@"distance_value"];

}

-(void) defaultDataParsing
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        delegate.distancestring = [[responseDictionary objectForKey:@"result"] objectForKey:@"distance_type"];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [advanceSearchPageTabel reloadData];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
    }
}

-(void) categoryDataParing
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getcategory",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        [delegate.getcategoryDict removeAllObjects];
                        [delegate.getcategoryDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [advanceSearchPageTabel reloadData];
                        });
                        NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                        [countryListArray addObjectsFromArray:[delegate.getcategoryDict objectForKey:@"country"]];
                        for (int i=0;i<[[delegate.getcategoryDict objectForKey:@"country"]count]; i++)
                        {
                            if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                            {
                                [countryListArray removeObjectAtIndex:i];
                                [delegate.getcategoryDict setObject:countryListArray forKey:@"country"];
                                break;
                            }
                        }                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
    }
}



- (void)logControlEvent:(TTRangeSlider *)sender
{
        minimumPrice = sender.selectedMinimum;
        maximumPrice = sender.selectedMaximum;
    [minPrice setText:[NSString stringWithFormat:@"%.0f",sender.selectedMinimum]];
    
    [maxPrice setText:[NSString stringWithFormat:@"%.0f",sender.selectedMaximum]];
    if ([maxPrice.text isEqualToString:@"5000"]) {
        [maxPrice setText:@"5000+"];
    }
    
    
}

- (void)rangeSliderEvent:(TTRangeSlider *)sender
{
    int index =(int)[sender tag];
  
    NSLog(@"index %d",index);
//    NSMutableDictionary * filterParams;
//    NSDictionary * filterDict = [[delegate.HomeSearchArray objectAtIndex:10] objectAtIndex:index];
//
//    filterParams = [[NSMutableDictionary alloc] initWithDictionary:filterDict];
//    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
//    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
//
//        [filterParams removeObjectForKey:@"sel_max_value"];
//        [filterParams removeObjectForKey:@"sel_min_value"];
//        [filterParams setObject:maximumRange forKey:@"sel_max_value"];
//        [filterParams setObject:minimumRange forKey:@"sel_min_value"];
//        [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:index withObject:filterParams];
//
    UILabel *minlabel = (UILabel *)[self.view viewWithTag:[sender tag]+10000];
    UILabel *maxlabel = (UILabel *)[self.view viewWithTag:[sender tag]+20000];

    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
    [minlabel setText:minimumRange];
    [maxlabel setText:maximumRange];
    
//    [advanceSearchPageTabel reloadData];
}

- (void)didEndTouchesInRangeSlider:(TTRangeSlider *)sender{
    
    
    NSLog(@"end range slider");

    int index =(int)[sender tag];
    
    NSMutableDictionary * filterParams;
    NSDictionary * filterDict = [[delegate.HomeSearchArray objectAtIndex:10] objectAtIndex:index];
    
    filterParams = [[NSMutableDictionary alloc] initWithDictionary:filterDict];
    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
    
    [filterParams removeObjectForKey:@"sel_max_value"];
    [filterParams removeObjectForKey:@"sel_min_value"];
    [filterParams setObject:maximumRange forKey:@"sel_max_value"];
    [filterParams setObject:minimumRange forKey:@"sel_min_value"];
    [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:index withObject:filterParams];
    
    UILabel *minlabel = (UILabel *)[self.view viewWithTag:[sender tag]+10000];
    UILabel *maxlabel = (UILabel *)[self.view viewWithTag:[sender tag]+20000];
    
    [minlabel setText:maximumRange];
    [maxlabel setText:minimumRange];
    
    [advanceSearchPageTabel reloadData];
}
- (void)didStartTouchesInRangeSlider:(TTRangeSlider *)sender{
    NSLog(@"start range slider");

}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
- (void)dealloc {
    [FilterView release];
    [SaveFilter release];
    [super dealloc];
}

@end
