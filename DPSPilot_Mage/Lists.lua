-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit 30d602a, unchanged.
-- Written by tools/build_lists.py: do not edit by hand.
local _, ns = ...
ns.lists = {}

-- ui/specs/mage/dps/apls/arcane.apl.json
ns.lists.arcane = {
	["priorityList"] = {
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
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
				["groupReference"] = {
					["groupName"] = "Evocation",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 400589,
									},
									["includeReactionTime"] = true,
								},
							},
							{
								["spellIsReady"] = {
									["spellId"] = {
										["spellId"] = 1326082,
									},
								},
							},
						},
					},
				},
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["auraIsActive"] = {
						["auraId"] = {
							["spellId"] = 400589,
						},
						["includeReactionTime"] = true,
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10212,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["spellIsReady"] = {
						["spellId"] = {
							["spellId"] = 1326082,
						},
					},
				},
				["strictSequence"] = {
					["actions"] = {
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 12043,
								},
							},
						},
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 1326082,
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
						["spellId"] = 1326082,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10199,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1239700,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Evocation",
			["actions"] = {
				{
					["action"] = {
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["spellId"] = 1259705,
											},
										},
									},
								},
							},
						},
						["strictSequence"] = {
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 1259705,
										},
									},
								},
								{
									["channelSpell"] = {
										["spellId"] = {
											["spellId"] = 12051,
										},
										["interruptIf"] = {
											["cmp"] = {
												["op"] = "OpGe",
												["lhs"] = {
													["currentManaPercent"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "99%",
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
					["action"] = {
						["condition"] = {
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["spellIsKnown"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["spellIsReady"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 1270842,
											},
										},
									},
								},
							},
						},
						["channelSpell"] = {
							["spellId"] = {
								["spellId"] = 12051,
							},
							["interruptIf"] = {
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "99%",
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
}

-- ui/specs/mage/dps/apls/arcaneFireFill.apl.json
ns.lists.arcaneFire = {
	["priorityList"] = {
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["auraNumStacks"] = {
											["auraId"] = {
												["spellId"] = 400625,
											},
											["includeReactionTime"] = true,
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "3",
										},
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 18809,
											},
										},
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 18809,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["spellTimeToReady"] = {
								["spellId"] = {
									["spellId"] = 10199,
									["rank"] = 7,
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "200ms",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10199,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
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
				["groupReference"] = {
					["groupName"] = "Evocation",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 400589,
									},
									["includeReactionTime"] = true,
								},
							},
							{
								["spellIsReady"] = {
									["spellId"] = {
										["spellId"] = 1326082,
									},
								},
							},
						},
					},
				},
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["auraIsActive"] = {
						["auraId"] = {
							["spellId"] = 400589,
						},
						["includeReactionTime"] = true,
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10212,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["spellIsReady"] = {
						["spellId"] = {
							["spellId"] = 1326082,
						},
					},
				},
				["strictSequence"] = {
					["actions"] = {
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 12043,
								},
							},
						},
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 1326082,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["auraNumStacks"] = {
											["auraId"] = {
												["spellId"] = 400573,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "3",
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["auraRemainingTime"] = {
											["auraId"] = {
												["spellId"] = 400573,
											},
										},
									},
									["rhs"] = {
										["spellCastTime"] = {
											["spellId"] = {
												["spellId"] = 1239700,
											},
										},
									},
								},
							},
							{
								["and"] = {
									["vals"] = {
										{
											["not"] = {
												["val"] = {
													["spellIsCasting"] = {
														["spellId"] = {
															["spellId"] = 1239700,
														},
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
															["spellId"] = 400573,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "4",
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
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1239700,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1326082,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["currentManaPercent"] = {},
						},
						["rhs"] = {
							["math"] = {
								["op"] = "OpAdd",
								["lhs"] = {
									["const"] = {
										["val"] = "20%",
									},
								},
								["rhs"] = {
									["math"] = {
										["op"] = "OpMul",
										["lhs"] = {
											["math"] = {
												["op"] = "OpDiv",
												["lhs"] = {
													["remainingTime"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "1s",
													},
												},
											},
										},
										["rhs"] = {
											["const"] = {
												["val"] = "1.3%",
											},
										},
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1239700,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10207,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Evocation",
			["actions"] = {
				{
					["action"] = {
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["spellId"] = 1259705,
											},
										},
									},
								},
							},
						},
						["strictSequence"] = {
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 1259705,
										},
									},
								},
								{
									["channelSpell"] = {
										["spellId"] = {
											["spellId"] = 12051,
										},
										["interruptIf"] = {
											["cmp"] = {
												["op"] = "OpGe",
												["lhs"] = {
													["currentManaPercent"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "99%",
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
					["action"] = {
						["condition"] = {
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["spellIsKnown"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["spellIsReady"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 1270842,
											},
										},
									},
								},
							},
						},
						["channelSpell"] = {
							["spellId"] = {
								["spellId"] = 12051,
							},
							["interruptIf"] = {
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "99%",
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
}

-- ui/specs/mage/dps/apls/deepFire.apl.json
ns.lists.fire = {
	["priorityList"] = {
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLt",
						["lhs"] = {
							["currentMana"] = {},
						},
						["rhs"] = {
							["spellCurrentCost"] = {
								["spellId"] = {
									["spellId"] = 18809,
								},
							},
						},
					},
				},
				["groupReference"] = {
					["groupName"] = "Evocation",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["auraNumStacks"] = {
											["auraId"] = {
												["spellId"] = 400625,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "3",
										},
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 18809,
											},
										},
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 18809,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["spellTimeToReady"] = {
								["spellId"] = {
									["spellId"] = 10199,
									["rank"] = 7,
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "200ms",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10199,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["or"] = {
									["vals"] = {
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraNumStacks"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "5",
													},
												},
											},
										},
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraRemainingTime"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "5",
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
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraNumStacks"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "4",
													},
												},
											},
										},
										{
											["not"] = {
												["val"] = {
													["spellIsCasting"] = {
														["spellId"] = {
															["spellId"] = 10207,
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
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10207,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpEq",
						["lhs"] = {
							["auraNumStacks"] = {
								["sourceUnit"] = {
									["type"] = "Target",
								},
								["auraId"] = {
									["spellId"] = 22959,
								},
								["includeReactionTime"] = true,
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "5",
							},
						},
					},
				},
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["or"] = {
									["vals"] = {
										{
											["auraIsInactive"] = {
												["auraId"] = {
													["spellId"] = 400573,
												},
												["includeReactionTime"] = true,
											},
										},
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraRemainingTime"] = {
														["auraId"] = {
															["spellId"] = 400573,
														},
													},
												},
												["rhs"] = {
													["spellCastTime"] = {
														["spellId"] = {
															["spellId"] = 1239700,
														},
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
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 1239700,
											},
										},
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1239700,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["auraIsActive"] = {
						["auraId"] = {
							["spellId"] = 400589,
						},
						["includeReactionTime"] = true,
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10212,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["spellTimeToReady"] = {
								["spellId"] = {
									["spellId"] = 10199,
								},
							},
						},
						["rhs"] = {
							["spellCastTime"] = {
								["spellId"] = {
									["spellId"] = 10151,
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10151,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10207,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Evocation",
			["actions"] = {
				{
					["action"] = {
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["spellId"] = 1259705,
											},
										},
									},
								},
							},
						},
						["strictSequence"] = {
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 1259705,
										},
									},
								},
								{
									["channelSpell"] = {
										["spellId"] = {
											["spellId"] = 12051,
										},
										["interruptIf"] = {
											["cmp"] = {
												["op"] = "OpGe",
												["lhs"] = {
													["currentManaPercent"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "99%",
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
					["action"] = {
						["condition"] = {
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["spellIsKnown"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["spellIsReady"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 1270842,
											},
										},
									},
								},
							},
						},
						["channelSpell"] = {
							["spellId"] = {
								["spellId"] = 12051,
							},
							["interruptIf"] = {
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "99%",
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
}

-- ui/specs/mage/dps/apls/ffb.apl.json
ns.lists.frostfire = {
	["priorityList"] = {
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLt",
						["lhs"] = {
							["currentMana"] = {},
						},
						["rhs"] = {
							["spellCurrentCost"] = {
								["spellId"] = {
									["spellId"] = 18809,
								},
							},
						},
					},
				},
				["groupReference"] = {
					["groupName"] = "Evocation",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["or"] = {
									["vals"] = {
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraNumStacks"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "5",
													},
												},
											},
										},
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraRemainingTime"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "5",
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
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraNumStacks"] = {
														["sourceUnit"] = {
															["type"] = "Target",
														},
														["auraId"] = {
															["spellId"] = 22959,
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "4",
													},
												},
											},
										},
										{
											["not"] = {
												["val"] = {
													["spellIsCasting"] = {
														["spellId"] = {
															["spellId"] = 10207,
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
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10207,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpEq",
						["lhs"] = {
							["auraNumStacks"] = {
								["sourceUnit"] = {
									["type"] = "Target",
								},
								["auraId"] = {
									["spellId"] = 22959,
								},
								["includeReactionTime"] = true,
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "5",
							},
						},
					},
				},
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["auraNumStacks"] = {
											["auraId"] = {
												["spellId"] = 400625,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "3",
										},
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 18809,
											},
										},
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 18809,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLt",
						["lhs"] = {
							["auraNumStacks"] = {
								["auraId"] = {
									["spellId"] = 400669,
								},
								["includeReactionTime"] = true,
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10199,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1237313,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Evocation",
			["actions"] = {
				{
					["action"] = {
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["spellId"] = 1259705,
											},
										},
									},
								},
							},
						},
						["strictSequence"] = {
							["actions"] = {
								{
									["castSpell"] = {
										["spellId"] = {
											["spellId"] = 1259705,
										},
									},
								},
								{
									["channelSpell"] = {
										["spellId"] = {
											["spellId"] = 12051,
										},
										["interruptIf"] = {
											["cmp"] = {
												["op"] = "OpGe",
												["lhs"] = {
													["currentManaPercent"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "99%",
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
					["action"] = {
						["condition"] = {
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["spellIsKnown"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["spellIsReady"] = {
													["spellId"] = {
														["spellId"] = 1259705,
													},
												},
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 1270842,
											},
										},
									},
								},
							},
						},
						["channelSpell"] = {
							["spellId"] = {
								["spellId"] = 12051,
							},
							["interruptIf"] = {
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "99%",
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
}

-- ui/specs/mage/dps/apls/frost.apl.json
ns.lists.frost = {
	["priorityList"] = {
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["currentManaPercent"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "5%",
							},
						},
					},
				},
				["groupReference"] = {
					["groupName"] = "Mana Tools",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["auraIsActive"] = {
						["auraId"] = {
							["spellId"] = 400669,
						},
						["includeReactionTime"] = true,
					},
				},
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["numberTargets"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "3",
							},
						},
					},
				},
				["groupReference"] = {
					["groupName"] = "AOE",
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["spellTimeToReady"] = {
								["spellId"] = {
									["spellId"] = 10161,
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "7",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 12472,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpEq",
						["lhs"] = {
							["auraNumStacks"] = {
								["sourceUnit"] = {
									["type"] = "CurrentTarget",
								},
								["auraId"] = {
									["spellId"] = 12579,
								},
								["includeReactionTime"] = true,
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "5",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10161,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpEq",
									["lhs"] = {
										["auraNumStacks"] = {
											["auraId"] = {
												["spellId"] = 400669,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "1",
										},
									},
								},
							},
							{
								["spellIsCasting"] = {
									["spellId"] = {
										["spellId"] = 10181,
									},
								},
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1240047,
					},
				},
			},
		},
		{
			["action"] = {
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["auraRemainingTime"] = {
								["auraId"] = {
									["spellId"] = 1326891,
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "3",
							},
						},
					},
				},
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 13033,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10181,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Mana Tools",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1259705,
							},
						},
					},
				},
				{
					["action"] = {
						["channelSpell"] = {
							["spellId"] = {
								["spellId"] = 12051,
							},
							["interruptIf"] = {
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "99%",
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
			["name"] = "AOE",
			["actions"] = {
				{
					["action"] = {
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 400669,
										},
										["includeReactionTime"] = true,
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "1",
									},
								},
							},
						},
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10161,
							},
						},
					},
				},
				{
					["action"] = {
						["condition"] = {
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["auraNumStacks"] = {
										["auraId"] = {
											["spellId"] = 400669,
										},
										["includeReactionTime"] = true,
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "1",
									},
								},
							},
						},
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1240047,
							},
						},
					},
				},
				{
					["action"] = {
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["spellTimeToReady"] = {
													["spellId"] = {
														["spellId"] = 10161,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "5",
												},
											},
										},
									},
								},
							},
						},
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 12472,
							},
						},
					},
				},
				{
					["action"] = {
						["condition"] = {
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 13033,
								},
								["includeReactionTime"] = true,
							},
						},
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 13033,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10187,
							},
						},
					},
				},
			},
		},
	},
}
