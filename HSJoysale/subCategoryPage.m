//
//  subCategoryPage.m
//  HSJoysale
//
//  Created by HTS-Product on 25/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "subCategoryPage.h"

@interface subCategoryPage ()

@end

@implementation subCategoryPage

- (void)viewDidLoad {
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [listTableview setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-115)];
    listTableview.delegate = self;
    listTableview.dataSource = self;
    
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[self.categoryDict objectForKey:@"category_name"]];
//    filterArray = [[NSMutableArray alloc] initWithArray:[self.categoryDict objectForKey:@"filters"]];
//    [self arrangeFilterArray];
    
    
    //Functionality
    listArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    listMainArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    listTempArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    
    //Function call
    [self barButtonFunction];
    [self viewAppearance];
    [listTableview reloadData];
    
    [super viewDidLoad];
}
#pragma mark  appearance

- (void) viewAppearance
{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

//    self.tabBarController.tabBar.layer.zPosition = -1;
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - barButtonFunctions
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
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    self.navigationController.view.backgroundColor = whitecolor;

    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[self.categoryDict objectForKey:@"category_name"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
    
    //search view
    UIView * searchView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 50)];
    searchView.backgroundColor = AppThemeColor;
    
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,40, 40)];
    
    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    UITextField * searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 5, delegate.windowWidth-40, 40)];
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
    [searchView addSubview:searchTF];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    [self.view addSubview:searchView];
}

#pragma mark Back Button action

-(void)backBtnTapped
{
    if ([[delegate.HomeSearchArray objectAtIndex:7] isEqualToString:@""]) {
        [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
        [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];

    }
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 51;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [listArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    NSDictionary * subCategory = [listArray objectAtIndex:indexPath.row];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    
    
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
    [subcategoryLbl setFrame:CGRectMake(20,0,delegate.windowWidth-40,50)];
    [subcategoryLbl setText:[subCategory valueForKey:@"sub_name"]];
    [subcategoryLbl setTextColor:headercolor];
    [subcategoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [contentview addSubview:subcategoryLbl];
    
    UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
    [checkiconimg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];
    if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:7]] isEqualToString:[subCategory valueForKey:@"sub_id"]]) {
        [subcategoryLbl setTextColor:AppThemeColor];
        [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
        [contentview addSubview:checkiconimg];
    }
    
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [subcategoryLbl setTextAlignment:NSTextAlignmentRight];
        [checkiconimg setFrame:CGRectMake(10, 10, 30, 30)];
    }
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary * subCategory = [listArray objectAtIndex:indexPath.row];
    
        [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:[subCategory objectForKey:@"sub_id"]];
        [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:[subCategory objectForKey:@"sub_name"]];
        
        for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
            if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:6]]]){
                filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"filters"]];
                [filterArray addObjectsFromArray:[subCategory objectForKey:@"filters"]];
                break;
            }
        }
    
    [self arrangeFilterArray];
    if ([self.viewType isEqualToString:@"categorytab"]) {
        [delegate.tabViewControllerObj.tabBarController selectTab:0];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


- (void)dealloc {
    [MainView release];
    [listTableview release];
    [super dealloc];
}

//text field delegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}
-(BOOL)textFieldShouldClear:(UITextField *)textField
{
    textField.text = @"";
    [textField resignFirstResponder];
    [listArray  removeAllObjects];
    listArray = [listMainArray mutableCopy];
    [self checkListAvailability];
    return NO;
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    // NSLog(@"textfield %@ and replace string %ta@",textField,string);
    if ([listMainArray count]==0) {
    }else{
        NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        listTableview.hidden = NO;
        [listArray  removeAllObjects];// remove all data that belongs to previous search
        if([newString isEqualToString:@""]||newString ==nil){
            listTableview.hidden = NO;
            listArray = [listMainArray mutableCopy];
            [self checkListAvailability];
            return YES;
        }
        NSInteger counter = 0;
        for(NSDictionary *dict in listTempArray){
            NSString *name = [[NSString alloc] init];
            name = [dict valueForKey:@"sub_name"];
            NSRange check = [name rangeOfString:newString options:NSCaseInsensitiveSearch];
            if(check.location != NSNotFound)
                [listArray addObject:dict];
            counter++;
        }
        [self checkListAvailability];
    }
    return YES;
}


#pragma check User interest
-(void)checkListAvailability{
    if ([listArray count]==0) {
        [listTableview setHidden:YES];
    }else{
        [listTableview setHidden:NO];
        [listTableview reloadData];
    }
}

-(void)arrangeFilterArray{
    NSMutableArray * newArray = [[NSMutableArray alloc] init];
    for (NSDictionary * dict in filterArray) {
        NSMutableDictionary * newDict = [[NSMutableDictionary alloc] init];
        NSString * filter_type = [dict valueForKey:@"type"];
        [newDict setObject:[dict valueForKey:@"label"] forKey:@"parent_label"];
        [newDict setObject:[dict valueForKey:@"id"] forKey:@"parent_id"];
        [newDict setObject:filter_type forKey:@"type"];
        
        if([filter_type isEqualToString:@"range"]){
            [newDict setObject:@"" forKey:@"value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"min_value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"sel_max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"sel_min_value"];
        }else if ([filter_type isEqualToString:@"dropdown"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
        }else if ([filter_type isEqualToString:@"multilevel"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
            [newDict setObject:@"" forKey:@"subparent_label"];
            [newDict setObject:@"" forKey:@"subparent_id"];
        }
        [newArray addObject:newDict];
    }
    
        [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:newArray];
        [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:filterArray];
}
@end
