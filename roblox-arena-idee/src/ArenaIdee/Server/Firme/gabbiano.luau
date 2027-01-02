-- GABBIANO (stella G, summon): i gabbiani urlano e beccano come sempre, ma ogni tanto uno fa lo
-- SCHIACCIA-VONGOLE: sale in alto con una vongola gigante nel becco, sotto il nemico si allarga il
-- cerchio e "CRACK!" la lascia cadere per aprirla. Dal guscio rotto esce un profumino: tutto lo stormo
-- arriva in picchiata strillando "MIEI! MIEI!" e becca chi sta li' in mezzo, che resta frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(225, 200, 170)
	local SEA = Color3.fromRGB(80, 170, 230)

	local function clamDrop(me, t, rec)
		if me.clam or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		me.clam = true
		S.hold(me, 2.6)
		local h0 = me.hover or 6
		local P = S.ground(G.pos(t))
		-- la vongola: due valve tenute nel becco
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4), color = item.colors[3] or SHELL, mat = "Marble", life = 3 })
		local bot = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4), color = SHELL, mat = "Marble", life = 3 })
		local st = { held = true, pos = G.pos(me) }
		local function putClam(p, gap)
			if top.Parent then
				top.CFrame = CFrame.new(p + UP * (0.3 + gap)) * CFrame.Angles(0, 0, math.rad(90))
				bot.CFrame = CFrame.new(p - UP * (0.3 + gap)) * CFrame.Angles(0, 0, math.rad(90))
			end
		end
		S.say(me.model, "KIIAH!", c, 0.8)
		S.pose(me.model, "WingL", CFrame.Angles(0, 0, math.rad(-60)), 0.2)
		S.pose(me.model, "WingR", CFrame.Angles(0, 0, math.rad(60)), 0.2)
		local from = me.pos
		S.anim(0.8, function(a)
			if me.alive then
				me.pos = from:Lerp(P, S.ease.inOut(a))
				me.hover = h0 + (16 - h0) * a
				me.facing = G.flatDir(from, P)
			end
		end)
		S.loop(function(dt, tt)
			if not (st.held and top.Parent and me.alive) or tt > 2 then
				return false
			end
			putClam(G.pos(me) - UP * 1.6, 0)
			return true
		end, 2.1)
		S.warn(P, 3.5, 1, c)
		S.seq({
			-- la lascia cadere
			{ 0.9, function()
				st.held = false
				if not (top.Parent and S.alive(rec)) then
					return
				end
				local p0 = top.Position - UP * 0.3
				S.anim(0.25, function(a)
					putClam(p0:Lerp(P + UP * 0.6, a * a), 0)
				end, function()
					S.show("label", P + UP * 5, { tx = "CRACK!", c = SHELL, size = 1.2 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(me, P, 3.5, 6 * k, { knock = 10, up = 15, stun = 0.4, fx = item.fx, bag = rec })
					S.fly(top, top.Position, P + Vector3.new(3, 0.3, 1), 0.4, 3, nil, 1)
					S.fly(bot, bot.Position, P + Vector3.new(-3, 0.3, -1), 0.4, 2, nil, -1)
					S.fade(top, 1.2)
					S.fade(bot, 1.2)
					S.warn(P, 4, 0.6, c)
					S.show("smoke", P + UP, { c = SHELL, n = 4 })
				end)
			end },
			-- tutto lo stormo in picchiata
			{ 1.3, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, #rec.units do
					local b = rec.units[i]
					if b.alive and b.model and b.model.Parent then
						S.say(b.model, (i % 2 == 1) and "MIEI! MIEI!" or "MIEEEI!", SEA, 0.8)
						S.hold(b, 1.2)
						local bf = b.pos
						local spot = P + Vector3.new(math.cos(i * 2.1) * 2, 0, math.sin(i * 2.1) * 2)
						local bh = b.hover or 6
						S.anim(0.5, function(a)
							if b.alive then
								b.pos = bf:Lerp(spot, S.ease.out(a))
								b.hover = bh + (1.5 - bh) * a
							end
						end)
					end
				end
			end },
			{ 1.85, function()
				if not S.alive(rec) then
					return
				end
				S.show("props", P + UP * 2, { mode = "wedge", c = Color3.new(1, 1, 1), n = 10, size = 0.4 })
				S.show("label", P + UP * 6, { tx = "BECCA BECCA!", c = SEA, size = 1 })
				S.hit(me, P, 4, 3 * k, { knock = 6, fx = item.fx, bag = rec })
				S.status(t, "confuse", 1.5, 1, me)
			end },
			{ 2.2, function()
				if S.alive(rec) then
					S.hit(me, P, 4, 3 * k, { knock = 25, up = 12, fx = item.fx, bag = rec })
				end
				S.pose(me.model, "WingL", CFrame.new(), 0.2)
				S.pose(me.model, "WingR", CFrame.new(), 0.2)
				me.hover = h0
				me.clam = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.gabN = (rec.gabN or 0) + 1
			u.special = {
				every = 8,
				range = 40,
				pause = 1,
				next = G.now() + 0.5 + (rec.gabN - 1) * 3,
				fn = function(me, t)
					return clamDrop(me, t, rec)
				end,
			}
		end,
	}
end
