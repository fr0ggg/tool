-- FENICE (stella B): la fenice fa a turno due cose.
--  - PIOGGIA DI PIUME: vola sopra il nemico e gli gira attorno ad ali aperte, lasciando cadere piume
--    infuocate (ognuna col suo cerchio a terra) che bruciano chi e' sotto.
--  - FINE E RINASCITA (quando e' ferita o alla seconda mossa): sale, si accende tutta, un cerchio di
--    fuoco l'avverte e poi esplode in fiamme. Al suo posto resta un uovo di brace che trema, si crepa
--    ("CRACK!") e ne rinasce la fenice, che cura te e torna in piena forma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local EMBER = Color3.fromRGB(200, 50, 20)

	local function featherRain(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		S.hold(me, 3)
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "WingL", CFrame.new(), 0.2)
				S.pose(model, "WingR", CFrame.new(), 0.2)
			end
		end
		-- 1) vola sopra il nemico
		local from = me.pos
		S.say(model, "KIIIAAA!", c, 0.8)
		S.anim(0.5, function(a)
			if me.alive then
				local goal = t.alive and S.ground(G.pos(t)) or from
				me.pos = S.ground(from:Lerp(goal, S.ease.inOut(a)))
				me.hover = 8 + 5 * a
			end
		end)
		local cnt = {}
		local seen = {}
		S.seq({
			-- 2) gli gira sopra ad ali aperte e lascia cadere le piume: ognuna ha il suo cerchio
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(35)), 0.15)
				S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-35)), 0.15)
				local center = S.ground(me.pos)
				S.anim(1.5, function(a)
					if me.alive then
						if t.alive then
							center = center:Lerp(S.ground(G.pos(t)), 0.08)
						end
						local ang = a * math.pi * 3
						me.pos = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4)
						me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						me.hover = 13 + math.sin(a * 10) * 0.8
					end
				end)
				for i = 1, 7 do
					G.after((i - 1) * 0.2, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						local aim = t.alive and G.pos(t) or center
						local sp = S.ground(aim + Vector3.new(math.random(-15, 15) / 10, 0, math.random(-15, 15) / 10))
						S.warn(sp, 2.6, 0.65, c)
						local fe = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.6, 1.6), color = c, neon = true, life = 1.2 })
						S.fly(fe, G.pos(me) + UP * (me.hover or 10), sp + UP * 0.3, 0.65, 1, function()
							S.fx("pop", { pos = sp, r = 2.5, c = c })
							local _, list = S.hit(me, sp, 2.6, 4 * k, { knock = 8, burn = 2, skip = seen, fx = item.fx, bag = rec })
							for j = 1, #list do
								local o = list[j].u
								cnt[o] = (cnt[o] or 0) + 1
								if cnt[o] >= 3 then
									seen[o] = true
								end
							end
							S.fade(fe, 0.3)
						end, 2)
					end, "piume")
				end
			end },
			{ 2.3, done },
		})
	end

	local function rebirth(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		S.hold(me, 4.6)
		me.reborn = true
		local h0 = me.hover or 8
		-- 1) si porta sopra il nemico e si accende: cerchio d'avviso
		S.say(model, "FUOCO ETERNO!", c, 0.9)
		S.show("tint", model, { c = c, dur = 0.9 })
		local from = me.pos
		local at = S.ground(t.alive and from:Lerp(G.pos(t), 0.85) or from)
		S.anim(0.9, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(at, S.ease.out(math.min(1, a * 1.6))))
				me.hover = h0 - (h0 - 4) * a
			end
		end)
		S.warn(at, 7, 0.9, c)
		local egg
		local function done()
			if egg then
				S.remove(egg)
			end
			me.untargetable = nil
			me.busy = nil
			S.release(me)
		end
		S.seq({
			-- 2) esplode in fiamme e sparisce
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.fx("blast", { pos = at + UP * 3, r = 7, c = c })
				S.fx("nova", { pos = at + UP * 1, r = 8, c = Color3.fromRGB(255, 220, 120) })
				S.show("shake", at, { r = 20, size = 0.8 })
				S.hit(me, at, 7, 11 * k, { knock = 45, up = 20, burn = 3, fx = item.fx, bag = rec })
				me.untargetable = true
				me.hover = -60
				-- 3) resta un uovo di brace che trema
				egg = S.part({ shape = "Ball", size = Vector3.new(2.2, 3, 2.2), cf = CFrame.new(at + UP * 1.5), color = EMBER, mat = "CrackedLava", life = 3 })
				S.anim(1.4, function(a)
					if egg.Parent then
						egg.CFrame = CFrame.new(at + UP * 1.5) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.12 * a)
						egg.Color = EMBER:Lerp(Color3.fromRGB(255, 180, 60), a)
					end
				end)
				S.say(at + UP * 4, "toc... toc...", Color3.fromRGB(255, 200, 150), 1.2)
			end },
			-- 4) CRACK! rinasce e cura
			{ 2.4, function()
				if egg then
					S.show("props", egg.Position, { c = EMBER, n = 10, mode = "wedge" })
					S.remove(egg)
					egg = nil
				end
				if not me.alive then
					done()
					return
				end
				S.say(at + UP * 5, "CRACK!", c, 0.7)
				S.fx("geyser", { pos = at, r = 3, c = c })
				me.hover = 0
				S.anim(0.8, function(a)
					if me.alive then
						me.hover = h0 * S.ease.out(a)
					end
				end)
				G.heal(me, me.maxHp or 200, me)
				local u = S.owner(rec)
				if u and u.alive then
					G.heal(u, math.floor(14 * k), u)
					S.fx("heal", { amt = math.floor(14 * k), pos = G.pos(u) + UP * 3 })
					S.show("sparkle", u, { c = c, n = 8, dur = 0.8 })
				end
				if me.model then
					S.say(me.model, "RINATA!", Color3.fromRGB(255, 220, 120), 0.9)
				end
			end },
			{ 3.3, done },
		})
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5.5,
				range = 34,
				pause = 3,
				next = G.now() + 1,
				fn = function(me, t)
					if me.busy or not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					me.busy = true
					me.dash = nil
					me.fn = (me.fn or 0) + 1
					local hurt = G.getHp(me) < (me.maxHp or 200) * 0.4
					if not me.reborn and (me.fn == 2 or hurt) then
						rebirth(me, t, rec)
					else
						featherRain(me, t, rec)
					end
					return true
				end,
			}
		end,
	}
end
