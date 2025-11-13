//
//  following.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * It shows particular user following user information we can follow,unfollow here too.
 */

#import "following.h"
#import "DefensiveClass.h"
#import "welcomeScreen.h"
#import "ProfileDetailPage.h"

@interface following ()

@end

@implementation following

#pragma mark - View Load
- (void)viewDidLoad
{
    //initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];


    followingArray = [[NSMutableArray alloc]initWithCapacity:0];
    refreshControl = [[UIRefreshControl alloc] init];

    //Appearance
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    
    
    //Properties
    
    [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-160)];
    mainView.layer.masksToBounds=YES;
    
    followingTableView.alwaysBounceVertical = YES;
    [followingTableView reloadData];
    [followingTableView setBackgroundColor:BackGroundColor];
    followingTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    followingTableView.separatorColor = [UIColor clearColor];
    if (is_iPhoneX) {
        [followingTableView setFrame:CGRectMake(0,5, delegate.windowWidth,  delegate.windowHeight-220)];
    }else{
        [followingTableView setFrame:CGRectMake(0,5, delegate.windowWidth,  delegate.windowHeight-190)];
    }
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [followingTableView addSubview:refreshControl];
    
    
    
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    [followingTableView addSubview:loadingErrorViewBG];

    localUserId = [delegate.userIDArray objectAtIndex:0];

    //FunctionCall
    [self noItemFindFunction];
    [self loadFollowingDatas];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [super viewDidLoad];
    
}
#pragma mark View Will Appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    //Appearance
    [self setNeedsStatusBarAppearanceUpdate];

    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];
    [followingTableView reloadData];
    pulltoRefresh = YES;
    [super viewWillAppear:animated];
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, 50, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoadig
{
    [followingTableView setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [followingTableView setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, 50, 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noFollowing"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    
}


#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([followingArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
}



#pragma mark - Data Parsing

-(void) loadFollowingDatas
{
    
//    [followingTableView reloadData];
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Followingdetails",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&limit=20&offset=0",restAuth,localUserId];
        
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
                {
                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:responseDictionary];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"]) {
                        if([[defaultDict objectForKey:@"result"] isEqual:[NSNull null]]){
                            
                        }else{
                            [followingArray addObjectsFromArray:[delegate.defensiveClassObj followPageData:[defaultDict objectForKey:@"result"]]];
                        }
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }else{
                    }
                }
                
                if([followingArray count]%20==0 && [followingArray count]>=20){
                    // Add infinite scroll handler
                    typeof(self) weakSelf = self;
                    [followingTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView)
                     {
                         [weakSelf bottomrefreshTable:^{
                             // Finish infinite scroll animations
                         }];
                     }];
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                pulltoRefresh = YES;
                [self checkIfhavsData];
                [refreshControl endRefreshing];
                [followingTableView finishInfiniteScroll];
                [followingTableView reloadData];
                });
            }
        }];
        [dataTask resume];
}
#pragma mark - scroll
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    //    NSLog(@"scrollView.contentOffset.y:%f",scrollView.contentOffset.y);
    if (scrollView.contentOffset.y < -60 && ![refreshControl isRefreshing]) {
        [refreshControl beginRefreshing];
        if(pulltoRefresh){
            [self refreshTable];
        }
    }
}
#pragma mark - PullDown Refresh

- (void)refreshTable
{
    pulltoRefresh = NO;
//    [followingArray removeAllObjects];
//    [followingTableView reloadData];
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Followingdetails",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&limit=20&offset=0",restAuth,localUserId];
    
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
            [followingArray removeAllObjects];
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            {
                NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                [defaultDict addEntriesFromDictionary:responseDictionary];
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"]) {
                    if([[defaultDict objectForKey:@"result"] isEqual:[NSNull null]]){
                        
                    }else{
                        [followingArray addObjectsFromArray:[delegate.defensiveClassObj followPageData:[defaultDict objectForKey:@"result"]]];
                    }
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else{
                }
            }
            
            if([followingArray count]%20==0 && [followingArray count]>=20){
                // Add infinite scroll handler
                typeof(self) weakSelf = self;
                [followingTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView)
                 {
                     [weakSelf bottomrefreshTable:^{
                         // Finish infinite scroll animations
                     }];
                 }];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                pulltoRefresh = YES;
                [self checkIfhavsData];
                [refreshControl endRefreshing];
                [followingTableView finishInfiniteScroll];
                [followingTableView reloadData];
            });
        }
    }];
    [dataTask resume];
}
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([followingArray count]%20==0 && [followingArray count]>=20){
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Followingdetails",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&limit=20&offset=%d",restAuth,localUserId,(int)[followingArray count]];
        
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
                {
                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:responseDictionary];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"]) {
                        if([[defaultDict objectForKey:@"result"] isEqual:[NSNull null]]){
                            
                        }else{
                            [followingArray addObjectsFromArray:[delegate.defensiveClassObj followPageData:[defaultDict objectForKey:@"result"]]];
                        }
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }else{
                    }
                }
                
                if([followingArray count]%20==0 && [followingArray count]>=20){
                    // Add infinite scroll handler
                    typeof(self) weakSelf = self;
                    [followingTableView addInfiniteScrollWithHandler:^(UICollectionView *collectionView)
                     {
                         [weakSelf bottomrefreshTable:^{
                             // Finish infinite scroll animations
                         }];
                     }];
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    pulltoRefresh = YES;
                    [self checkIfhavsData];
                    [refreshControl endRefreshing];
                    [followingTableView finishInfiniteScroll];
                    [followingTableView reloadData];
                });
            }
        }];
        [dataTask resume];
    }else{
        [refreshControl endRefreshing];
        [followingTableView finishInfiniteScroll];
        [followingTableView reloadData];
    }
    if(completion)
    {
        completion();
    }
}


#pragma mark TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 71;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [followingArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    @try
    {
        static NSString *cellIdentifier = @"cellIdentifier";
        
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        
        if (cell == nil)
        {
            cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                           reuseIdentifier:cellIdentifier] autorelease];
        }
        [[cell.contentView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
        cell.selectionStyle=UITableViewCellAccessoryNone;
        [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

        UIView * ContentView=[[[UIView alloc]init]autorelease];
        [ContentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 70)];
        [ContentView setBackgroundColor:[UIColor whiteColor]];
        
        UIImageView *userimage=[[[UIImageView alloc]init] autorelease];
        [userimage setFrame:CGRectMake(10,7.5,55,55)];
        [userimage sd_setImageWithURL:[NSURL URLWithString:[[followingArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        [userimage setContentMode:UIViewContentModeScaleAspectFill];
        [userimage.layer setMasksToBounds:YES];
        [userimage.layer setCornerRadius:27.5];
        
        UILabel *namelable=[[[UILabel alloc]init]autorelease];
        [namelable setFrame:CGRectMake(80,17,delegate.windowWidth-130, 20)];
        if (![[[followingArray objectAtIndex:indexPath.row]objectForKey:@"full_name"]isEqual:[NSNull null]])
        {
            [namelable setText:[[followingArray objectAtIndex:indexPath.row]objectForKey:@"full_name"]];
        }
        [namelable setTextColor:headercolor];
        [namelable setFont:[UIFont fontWithName:appFontRegular size:17]];
        namelable.backgroundColor=[UIColor clearColor];
        
        UILabel *userNameLabel=[[[UILabel alloc]init]autorelease];
        [userNameLabel setFrame:CGRectMake(80,37,delegate.windowWidth-90, 20)];
        [userNameLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [userNameLabel setTextColor:filterHeadercolor];
        [userNameLabel setText:[[followingArray objectAtIndex:indexPath.row]objectForKey:@"user_name"]];
        userNameLabel.backgroundColor=[UIColor clearColor];
        
        UIButton *followbutton=[[UIButton alloc]initWithFrame:CGRectMake(delegate.windowWidth-45, 20,35 ,30  )];
        followbutton.imageEdgeInsets = UIEdgeInsetsMake(5, 6, 5, 6);

        if([delegate.followerIdArray containsObject:[NSString stringWithFormat:@"%@",[[followingArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]]){
            [followbutton setImage:[UIImage imageNamed:@"Follow.png"] forState:UIControlStateNormal];
            [followbutton setBackgroundColor:AppThemeColor];
            [followbutton addTarget:self action:@selector(unfollowBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
        }
        else
        {
            [followbutton setImage:[UIImage imageNamed:@"unFollow.png"] forState:UIControlStateNormal];
            [followbutton setBackgroundColor:[UIColor colorWithRed:224.0/255.0 green:234.0/255.0 blue:241.0/255.0 alpha:1.0]];
            [followbutton addTarget:self action:@selector(followBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
        }
        
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if (![[[followingArray objectAtIndex:indexPath.row] objectForKey:@"user_id"]isEqual:[NSNull null]])
        {
            if ([[NSString stringWithFormat:@"%@",[defaultuser objectForKey:@"USERID"]] isEqualToString:[NSString stringWithFormat:@"%@",[[followingArray objectAtIndex:indexPath.row] valueForKey:@"user_id"]]])
                {
                    [followbutton setHidden:YES];
                }
                else
                {
                    [followbutton setHidden:NO];
                }
        }
        
        
        followbutton.layer.cornerRadius = 3;
        [followbutton addTarget:self action:@selector(followbuttonaction:) forControlEvents:UIControlEventTouchUpInside];
        followbutton.tag=indexPath.row;
        UIButton *proBtn = [[[UIButton alloc]init]autorelease];
        proBtn.frame = userimage.frame;
        [proBtn addTarget:self action:@selector(usergesterAction:) forControlEvents:UIControlEventTouchUpInside];
        [proBtn setBackgroundColor:[UIColor clearColor]];
      
        [proBtn setTag:[[[followingArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]intValue]];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [userNameLabel setTextAlignment:NSTextAlignmentRight];
            [namelable setTextAlignment:NSTextAlignmentRight];
//            [userimage setFrame:CGRectMake(delegate.windowWidth-65,7.5,55,55)];
//            [namelable setFrame:CGRectMake(55,17,delegate.windowWidth-130, 20)];
//            proBtn.frame = userimage.frame;
//            [userNameLabel setFrame:CGRectMake(55,37,delegate.windowWidth-130, 20)];
//            [followbutton setFrame:CGRectMake(10, 20,35 ,30 )];
            
            [userNameLabel setTransform:CGAffineTransformMakeScale(-1, 1)];
            [namelable setTransform:CGAffineTransformMakeScale(-1, 1)];
            [followbutton setTransform:CGAffineTransformMakeScale(-1, 1)];
            [proBtn setTransform:CGAffineTransformMakeScale(-1, 1)];
            [userimage setTransform:CGAffineTransformMakeScale(-1, 1)];

        }
        [ContentView addSubview:followbutton];
        [ContentView addSubview:namelable];
        [ContentView addSubview:userNameLabel];
        [ContentView addSubview:userimage];
        [ContentView addSubview:proBtn];
        [cell setBackgroundColor:[UIColor whiteColor]];
        [cell.contentView addSubview:ContentView];
        [cell.contentView setBackgroundColor:BackGroundColor];
        
        [userimage setBackgroundColor:clearcolor];
        
        return cell;
    }
    @catch(NSException *e)
    {
        
    }
}
#pragma mark  TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}
#pragma mark - redirect to other User profile

-(void)usergesterAction:(id) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)[sender tag]]intValue]==0){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
  
    }else{
        UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];

        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)[sender tag]]];
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender tag]]];        
        [vc pushViewController:newprofilePageObj animated:NO];
    }
}

#pragma mark - follow user buttonTapped

-(void)followBtnTapped:(id) sender
{
    @try {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }
        else{
            if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
            {
        [delegate.followerIdArray addObject:[NSString stringWithFormat:@"%@",[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]]];
//        [proxy Followuser:apiusername :apipassword :[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] :[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]];
                
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@Followuser",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]];
                    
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
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                            [defaultDict addEntriesFromDictionary:responseDictionary];
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            if([[defaultDict objectForKey:@"status"] isEqualToString:@"false"]){
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    NSString * msg;
                                    if ([[responseDictionary objectForKey:@"message"] isEqualToString:@"User Already Following"]) {
                                        msg = [delegate.languageDict objectForKey:@"User Already Following"];
                                    }else if([[NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"message"]] isEqualToString:@"User Already Not Following"]) {
                                        msg = [delegate.languageDict objectForKey:@"User Already Not Following"];
                                    }else{
                                        msg = [responseDictionary objectForKey:@"message"];
                                    }
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                 message:msg
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
                     
                                    
                                });
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }
                            dispatch_async(dispatch_get_main_queue(), ^{
                            [followingTableView reloadData];
                            });

                        }
                    }];
                    [dataTask resume];
                
            }
            else
            {
                welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
                
                [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
                //                [self.navigationController pushViewController:pageObj animated:YES];
                //                [pageObj release];
            }
        }
    } @catch (NSException *exception) {
        
    } @finally {
        
    }
}

#pragma mark - unfollow user buttonTapped

-(void)unfollowBtnTapped:(id) sender
{
    @try {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }
        else{
            if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
            {
                [delegate.followerIdArray removeObject:[NSString stringWithFormat:@"%@",[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]]];
                
//                [proxy Unfollowuser:apiusername :apipassword :[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] :[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]];
//                [followingTableView reloadData];
                
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@Unfollowuser",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[followingArray objectAtIndex:[sender tag]] valueForKey:@"user_id"]];
                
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
                        NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                        [defaultDict addEntriesFromDictionary:responseDictionary];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        if([[defaultDict objectForKey:@"status"] isEqualToString:@"false"]){
                            dispatch_async(dispatch_get_main_queue(), ^{
                                NSString * msg;
                                if ([[responseDictionary objectForKey:@"message"] isEqualToString:@"User Already Following"]) {
                                    msg = [delegate.languageDict objectForKey:@"User Already Following"];
                                }else if([[NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"message"]] isEqualToString:@"User Already Not Following"]) {
                                    msg = [delegate.languageDict objectForKey:@"User Already Not Following"];
                                }else{
                                    msg = [responseDictionary objectForKey:@"message"];
                                }
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                             message:msg
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];
                                                                
                            });


                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [followingTableView reloadData];
                        });
                        
                    }
                }];
                [dataTask resume];
            }else
            {
                welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
                
                [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
//                [self.navigationController pushViewController:pageObj animated:YES];
//                [pageObj release];
            }

        
        }
    } @catch (NSException *exception) {
        
    } @finally {
        
    }
}

#pragma mark Follow and unFollow User
-(IBAction)followbuttonaction:(id) sender
{
    [followingTableView reloadData];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)dealloc
{
    [mainView release];
    [followingTableView release];
    [super dealloc];
}

@end
