-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit 30d602a, unchanged.
-- Written by tools/build_lists.py: do not edit by hand.
local _, ns = ...
ns.lists = {}

-- ui/specs/paladin/retribution/apls/default.apl.siml
ns.lists.retribution = {
	["priorityList"] = {
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Move to melee",
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["spellInRange"] = {
								["spellId"] = {
									["spellId"] = 10333,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "MCP swap",
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20271,
					},
				},
				["condition"] = {
					["auraIsInactive"] = {
						["auraId"] = {
							["spellId"] = 20423,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["currentTime"] = {},
						},
						["rhs"] = {
							["variableRef"] = {
								["name"] = "delay_major_cds",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 24239,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["spellCastTime"] = {
											["spellId"] = {
												["spellId"] = 24239,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0s",
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["autoTimeSinceLast"] = {
											["autoType"] = "MainHandAuto",
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0.2s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10333,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "judge_realism_protection",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20423,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_swap_to_sof",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20293,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_swap_to_sor_from_sof",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20920,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_refresh_soc",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20293,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_refresh_sor",
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Consecration",
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Exorcism",
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Activate assigned aura",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10301,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Cast assigned judgement",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20308,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "has_assigned_judgement",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Prep Seal of Command",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20920,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "has_assigned_judgement",
												},
											},
										},
									},
									{
										["variableRef"] = {
											["name"] = "use_seal_of_command",
										},
									},
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "mcp_twist",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Prep Seal of Righteousness",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20293,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "has_assigned_judgement",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["variableRef"] = {
														["name"] = "mcp_twist",
													},
												},
												{
													["and"] = {
														["vals"] = {
															{
																["variableRef"] = {
																	["name"] = "use_seal_of_righteousness",
																},
															},
															{
																["or"] = {
																	["vals"] = {
																		{
																			["not"] = {
																				["val"] = {
																					["variableRef"] = {
																						["name"] = "use_seal_of_command",
																					},
																				},
																			},
																		},
																		{
																			["not"] = {
																				["val"] = {
																					["talentIsKnown"] = {
																						["talentId"] = {
																							["spellId"] = 20375,
																						},
																					},
																				},
																			},
																		},
																	},
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Move to melee",
			["actions"] = {
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move1",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20920,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "has_assigned_judgement",
										},
									},
									{
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 20375,
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["variableRef"] = {
														["name"] = "use_seal_of_command",
													},
												},
												{
													["not"] = {
														["val"] = {
															["variableRef"] = {
																["name"] = "use_seal_of_righteousness",
															},
														},
													},
												},
												{
													["talentIsKnown"] = {
														["talentId"] = {
															["spellId"] = 1310735,
														},
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "mcp_twist",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move1",
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move2",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20293,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "has_assigned_judgement",
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["variableRef"] = {
														["name"] = "mcp_twist",
													},
												},
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 1310735,
																},
															},
														},
													},
												},
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 20375,
																},
															},
														},
													},
												},
												{
													["not"] = {
														["val"] = {
															["variableRef"] = {
																["name"] = "use_seal_of_command",
															},
														},
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move2",
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move3",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "has_assigned_judgement",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move3",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Exorcism",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10314,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentManaPercent"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "10%",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Consecration",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20924,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentManaPercent"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "10%",
									},
								},
							},
						},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "has_assigned_judgement",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "use_seal_of_command",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "use_seal_of_righteousness",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "max_seal_of_command_stacks",
			["value"] = {
				["const"] = {
					["val"] = "3",
				},
			},
		},
		{
			["name"] = "max_seal_of_righteousness_stacks",
			["value"] = {
				["const"] = {
					["val"] = "1",
				},
			},
		},
		{
			["name"] = "delay_major_cds",
			["value"] = {
				["const"] = {
					["val"] = "0s",
				},
			},
		},
		{
			["name"] = "pull_range",
			["value"] = {
				["const"] = {
					["val"] = "25",
				},
			},
		},
		{
			["name"] = "melee_range",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "mcp_max_seal_of_righteousness_stacks",
			["value"] = {
				["const"] = {
					["val"] = "3",
				},
			},
		},
		{
			["name"] = "mcp_max_seal_of_fury_stacks",
			["value"] = {
				["const"] = {
					["val"] = "1",
				},
			},
		},
		{
			["name"] = "mcp_twist",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1310735,
								},
							},
						},
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["const"] = {
											["val"] = "false",
										},
									},
									{
										["const"] = {
											["val"] = "false",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1310735,
								},
							},
						},
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 13494,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["autoTimeSinceLast"] = {
										["autoType"] = "MainHandAuto",
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0.1s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_from_mcp",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "should_swap",
							},
						},
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["itemId"] = 0,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "40s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_to_sof",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "mcp_twist",
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20423,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 1311704,
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "mcp_max_seal_of_righteousness_stacks",
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
						{
							["variableRef"] = {
								["name"] = "judgement_outlasts_the_swap",
							},
						},
						{
							["variableRef"] = {
								["name"] = "can_pay_for_both_swaps",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_to_sor_from_sof",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "mcp_twist",
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20293,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["auraIsInactive"] = {
											["auraId"] = {
												["spellId"] = 20423,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["auraNumStacks"] = {
													["auraId"] = {
														["spellId"] = 1311701,
													},
												},
											},
											["rhs"] = {
												["variableRef"] = {
													["name"] = "mcp_max_seal_of_fury_stacks",
												},
											},
										},
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "can_pay_for_both_swaps",
			["value"] = {
				["cmp"] = {
					["op"] = "OpGe",
					["lhs"] = {
						["currentMana"] = {},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpAdd",
							["lhs"] = {
								["spellCurrentCost"] = {
									["spellId"] = {
										["spellId"] = 20423,
									},
								},
							},
							["rhs"] = {
								["spellCurrentCost"] = {
									["spellId"] = {
										["spellId"] = 20293,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_refresh_soc",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "mcp_twist",
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "use_seal_of_command",
										},
									},
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "use_seal_of_righteousness",
												},
											},
										},
									},
									{
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 1310735,
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["auraIsInactive"] = {
											["auraId"] = {
												["spellId"] = 20920,
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["auraIsActive"] = {
														["auraId"] = {
															["spellId"] = 20920,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["auraRemainingTime"] = {
																["auraId"] = {
																	["spellId"] = 20920,
																},
															},
														},
														["rhs"] = {
															["autoTimeToNext"] = {
																["autoType"] = "MainHandAuto",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["talentIsKnown"] = {
													["talentId"] = {
														["spellId"] = 1310735,
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["auraIsInactive"] = {
														["auraId"] = {
															["spellId"] = 20920,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["auraNumStacks"] = {
																["auraId"] = {
																	["spellId"] = 1311704,
																},
															},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "max_seal_of_righteousness_stacks",
															},
														},
													},
												},
											},
										},
									},
									{
										["variableRef"] = {
											["name"] = "twist_has_stopped",
										},
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_refresh_sor",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "mcp_twist",
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "use_seal_of_righteousness",
										},
									},
									{
										["not"] = {
											["val"] = {
												["talentIsKnown"] = {
													["talentId"] = {
														["spellId"] = 20375,
													},
												},
											},
										},
									},
									{
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 1310735,
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "use_seal_of_command",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["talentIsKnown"] = {
													["talentId"] = {
														["spellId"] = 20375,
													},
												},
											},
										},
									},
									{
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 1310735,
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["auraIsInactive"] = {
											["auraId"] = {
												["spellId"] = 20293,
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["auraIsActive"] = {
														["auraId"] = {
															["spellId"] = 20293,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["auraRemainingTime"] = {
																["auraId"] = {
																	["spellId"] = 20293,
																},
															},
														},
														["rhs"] = {
															["autoTimeToNext"] = {
																["autoType"] = "MainHandAuto",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["talentIsKnown"] = {
													["talentId"] = {
														["spellId"] = 1310735,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["talentIsKnown"] = {
													["talentId"] = {
														["spellId"] = 20375,
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["auraIsInactive"] = {
														["auraId"] = {
															["spellId"] = 20293,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["auraNumStacks"] = {
																["auraId"] = {
																	["spellId"] = 1311703,
																},
															},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "max_seal_of_command_stacks",
															},
														},
													},
												},
												{
													["or"] = {
														["vals"] = {
															{
																["auraIsInactive"] = {
																	["auraId"] = {
																		["spellId"] = 20920,
																	},
																},
															},
															{
																["variableRef"] = {
																	["name"] = "judgement_outlasts_the_swap",
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "judge_realism_protection",
			["value"] = {
				["cmp"] = {
					["op"] = "OpLe",
					["lhs"] = {
						["spellTimeToReady"] = {
							["spellId"] = {
								["spellId"] = 20271,
							},
						},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpSub",
							["lhs"] = {
								["spellFullCooldown"] = {
									["spellId"] = {
										["spellId"] = 20271,
									},
								},
							},
							["rhs"] = {
								["inputDelay"] = {},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "judgement_outlasts_the_swap",
			["value"] = {
				["cmp"] = {
					["op"] = "OpGe",
					["lhs"] = {
						["spellTimeToReady"] = {
							["spellId"] = {
								["spellId"] = 20271,
							},
						},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpAdd",
							["lhs"] = {
								["autoTimeToNext"] = {
									["autoType"] = "MainHandAuto",
								},
							},
							["rhs"] = {
								["spellGcdHastedDuration"] = {
									["spellId"] = {
										["spellId"] = 20293,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "twist_has_stopped",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20920,
								},
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20293,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 1311703,
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "max_seal_of_command_stacks",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 1311704,
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "max_seal_of_righteousness_stacks",
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/paladin/retribution/apls/holy_shock.apl.siml
ns.lists.holyShock = {
	["priorityList"] = {
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Move to melee",
				},
			},
		},
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["currentTime"] = {},
						},
						["rhs"] = {
							["variableRef"] = {
								["name"] = "delay_major_cds",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "MCP swap",
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20271,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20924,
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Cast selected seal",
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_refresh_seal",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10333,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20216,
					},
				},
				["condition"] = {
					["spellIsReady"] = {
						["spellId"] = {
							["spellId"] = 25902,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 25902,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 24239,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["spellCastTime"] = {
											["spellId"] = {
												["spellId"] = 24239,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0s",
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["autoTimeSinceLast"] = {
											["autoType"] = "MainHandAuto",
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0.2s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10314,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Activate assigned aura",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10301,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Cast assigned judgement",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20308,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Cast selected seal",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20293,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "is_using_seal_of_righteousness",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20920,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "is_using_seal_of_command",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Move to melee",
			["actions"] = {
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move to melee",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "has_assigned_judgement",
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move to melee",
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move to melee 2",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20924,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "has_assigned_judgement",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move to melee 2",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "has_assigned_judgement",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "use_seal_of_righteousness",
			["value"] = {
				["const"] = {
					["val"] = "false",
				},
			},
		},
		{
			["name"] = "use_seal_of_command",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "delay_major_cds",
			["value"] = {
				["const"] = {
					["val"] = "0s",
				},
			},
		},
		{
			["name"] = "pull_range",
			["value"] = {
				["const"] = {
					["val"] = "25",
				},
			},
		},
		{
			["name"] = "melee_range",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "should_swap",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 13494,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["autoTimeSinceLast"] = {
										["autoType"] = "MainHandAuto",
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0.1s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_from_mcp",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "should_swap",
							},
						},
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["itemId"] = 0,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "40s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_to_mcp",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "should_swap",
							},
						},
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["itemId"] = 0,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "32s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "35s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_refresh_sor",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20293,
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["auraRemainingTime"] = {
													["auraId"] = {
														["spellId"] = 20293,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "10s",
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 20924,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20293,
													},
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 25902,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20293,
													},
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 10333,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20293,
													},
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["and"] = {
														["vals"] = {
															{
																["not"] = {
																	["val"] = {
																		["targetIsMobType"] = {},
																	},
																},
															},
															{
																["not"] = {
																	["val"] = {
																		["targetIsMobType"] = {},
																	},
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["spellTimeToReady"] = {
																["spellId"] = {
																	["spellId"] = 10314,
																},
															},
														},
														["rhs"] = {
															["spellGcdHastedDuration"] = {
																["spellId"] = {
																	["spellId"] = 20293,
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_refresh_soc",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20920,
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["auraRemainingTime"] = {
													["auraId"] = {
														["spellId"] = 20920,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "10s",
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 20924,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20920,
													},
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 25902,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20920,
													},
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 10333,
													},
												},
											},
											["rhs"] = {
												["spellGcdHastedDuration"] = {
													["spellId"] = {
														["spellId"] = 20920,
													},
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["and"] = {
														["vals"] = {
															{
																["not"] = {
																	["val"] = {
																		["targetIsMobType"] = {},
																	},
																},
															},
															{
																["not"] = {
																	["val"] = {
																		["targetIsMobType"] = {},
																	},
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["spellTimeToReady"] = {
																["spellId"] = {
																	["spellId"] = 10314,
																},
															},
														},
														["rhs"] = {
															["spellGcdHastedDuration"] = {
																["spellId"] = {
																	["spellId"] = 20920,
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_refresh_seal",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "is_using_seal_of_righteousness",
										},
									},
									{
										["variableRef"] = {
											["name"] = "should_refresh_sor",
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "is_using_seal_of_command",
										},
									},
									{
										["variableRef"] = {
											["name"] = "should_refresh_soc",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "is_using_seal_of_righteousness",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 20375,
										},
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "use_seal_of_righteousness",
							},
						},
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "use_seal_of_command",
									},
								},
							},
						},
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 13494,
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["const"] = {
											["val"] = "false",
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["itemId"] = 0,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "10s",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "is_using_seal_of_command",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 20375,
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "use_seal_of_command",
							},
						},
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "is_using_seal_of_righteousness",
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/paladin/retribution/apls/uw_sor_sof.apl.siml
ns.lists.sealTwist = {
	["priorityList"] = {
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Move to melee",
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["spellInRange"] = {
								["spellId"] = {
									["spellId"] = 10333,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20271,
					},
				},
				["condition"] = {
					["auraIsInactive"] = {
						["auraId"] = {
							["spellId"] = 20423,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["currentTime"] = {},
						},
						["rhs"] = {
							["variableRef"] = {
								["name"] = "delay_major_cds",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 24239,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["spellCastTime"] = {
											["spellId"] = {
												["spellId"] = 24239,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0s",
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["autoTimeSinceLast"] = {
											["autoType"] = "MainHandAuto",
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "0.2s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10333,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "judge_realism_protection",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20423,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_swap_to_sof",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20293,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "should_swap_to_sor",
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Consecration",
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Exorcism",
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Activate assigned aura",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10301,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Cast assigned judgement",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20308,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "has_assigned_judgement",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Prep Seal of Righteousness",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20293,
							},
						},
						["condition"] = {
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "has_assigned_judgement",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Move to melee",
			["actions"] = {
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move1",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20293,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "has_assigned_judgement",
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move1",
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["sequence"] = {
							["name"] = "move2",
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "has_assigned_judgement",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["sequenceIsComplete"] = {
													["sequenceName"] = "move2",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Exorcism",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10314,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentManaPercent"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "10%",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "Consecration",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 20924,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentManaPercent"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "10%",
									},
								},
							},
						},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "has_assigned_judgement",
			["value"] = {
				["const"] = {
					["val"] = "true",
				},
			},
		},
		{
			["name"] = "max_seal_of_fury_stacks",
			["value"] = {
				["const"] = {
					["val"] = "1",
				},
			},
		},
		{
			["name"] = "max_seal_of_righteousness_stacks",
			["value"] = {
				["const"] = {
					["val"] = "3",
				},
			},
		},
		{
			["name"] = "delay_major_cds",
			["value"] = {
				["const"] = {
					["val"] = "0s",
				},
			},
		},
		{
			["name"] = "pull_range",
			["value"] = {
				["const"] = {
					["val"] = "25",
				},
			},
		},
		{
			["name"] = "melee_range",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "should_swap_to_sof",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20423,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 1311704,
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "max_seal_of_righteousness_stacks",
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
						{
							["variableRef"] = {
								["name"] = "judgement_outlasts_the_swap",
							},
						},
						{
							["variableRef"] = {
								["name"] = "can_pay_for_both_swaps",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "should_swap_to_sor",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 20293,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["auraIsInactive"] = {
											["auraId"] = {
												["spellId"] = 20423,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["auraNumStacks"] = {
													["auraId"] = {
														["spellId"] = 1311701,
													},
												},
											},
											["rhs"] = {
												["variableRef"] = {
													["name"] = "max_seal_of_fury_stacks",
												},
											},
										},
									},
								},
							},
						},
						{
							["variableRef"] = {
								["name"] = "judge_realism_protection",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "judge_realism_protection",
			["value"] = {
				["cmp"] = {
					["op"] = "OpLe",
					["lhs"] = {
						["spellTimeToReady"] = {
							["spellId"] = {
								["spellId"] = 20271,
							},
						},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpSub",
							["lhs"] = {
								["spellFullCooldown"] = {
									["spellId"] = {
										["spellId"] = 20271,
									},
								},
							},
							["rhs"] = {
								["inputDelay"] = {},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "judgement_outlasts_the_swap",
			["value"] = {
				["cmp"] = {
					["op"] = "OpGe",
					["lhs"] = {
						["spellTimeToReady"] = {
							["spellId"] = {
								["spellId"] = 20271,
							},
						},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpAdd",
							["lhs"] = {
								["autoTimeToNext"] = {
									["autoType"] = "MainHandAuto",
								},
							},
							["rhs"] = {
								["spellGcdHastedDuration"] = {
									["spellId"] = {
										["spellId"] = 20293,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "can_pay_for_both_swaps",
			["value"] = {
				["cmp"] = {
					["op"] = "OpGe",
					["lhs"] = {
						["currentMana"] = {},
					},
					["rhs"] = {
						["math"] = {
							["op"] = "OpAdd",
							["lhs"] = {
								["spellCurrentCost"] = {
									["spellId"] = {
										["spellId"] = 20423,
									},
								},
							},
							["rhs"] = {
								["spellCurrentCost"] = {
									["spellId"] = {
										["spellId"] = 20293,
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/paladin/protection/apls/default.apl.siml
ns.lists.protection = {
	["priorityList"] = {
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20271,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1310994,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["spellTimeToReady"] = {
								["spellId"] = {
									["spellId"] = 20271,
								},
							},
						},
						["rhs"] = {
							["math"] = {
								["op"] = "OpSub",
								["lhs"] = {
									["spellFullCooldown"] = {
										["spellId"] = {
											["spellId"] = 20271,
										},
									},
								},
								["rhs"] = {
									["inputDelay"] = {},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20423,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["auraRemainingTime"] = {
											["auraId"] = {
												["spellId"] = 20423,
											},
										},
									},
									["rhs"] = {
										["autoTimeToNext"] = {
											["autoType"] = "MainHandAuto",
										},
									},
								},
							},
							{
								["auraIsInactive"] = {
									["auraId"] = {
										["spellId"] = 20423,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20924,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 25902,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["not"] = {
									["val"] = {
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 1310905,
											},
										},
									},
								},
							},
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 20924,
									},
									["sourceUnit"] = {
										["type"] = "CurrentTarget",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1239570,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10333,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10314,
					},
				},
			},
		},
	},
	["groups"] = {},
	["valueVariables"] = {},
}
