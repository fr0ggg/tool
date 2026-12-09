-- ORCHESTRA (stella R, summon): i tre musicisti che suonano contro i nemici restano. Ogni tanto pero' si
-- devono ACCORDARE, come prima di ogni concerto: "ACCORDIAMOCI!", e ognuno suona la sua nota storta a caso
-- attorno al nemico ("SQUIIIK!", "PEEE?", "BWAAA!", ogni nota ha il suo cerchietto). Poi sopra di loro
-- compare la bacchetta del direttore: "TIC TIC TIC" sul leggio... SILENZIO. La bacchetta si alza e cala:
-- "FORTISSIMO!", tre raggi di musica partono insieme dai musicisti e si incontrano proprio sul nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 90)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local OOPS = { "SQUIIIK!", "PEEE?", "BWAAA!" }
	local OCOL = { Color3.fromRGB(255, 120, 180), Color3.fromRGB(120, 220, 255), Color3.fromRGB(190, 255, 120) }

	local function concert(me, t, rec)
		if rec.orcBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		rec.orcBusy = true
		S.hold(me, 2.7)
		local band = {}
		for i = 1, #(rec.units or {}) do
			local m = rec.units[i]
			if #band < 3 and m.alive and m.model and m.model.Parent then
				band[#band + 1] = m
			end
		end
		if #band == 0 then
			band[1] = me
		end
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos or G.pos(me), P)
		S.say(me.model, "ACCORDIAMOCI!", c, 0.7)
		-- le note storte: ognuna atterra a caso vicino al nemico, col suo cerchietto
		for i = 1, 3 do
			local m = band[((i - 1) % #band) + 1]
			G.after(0.1 + (i - 1) * 0.25, function()
				if not (S.alive(rec) and m.alive and m.model and m.model.Parent) then
					return
				end
				S.pose(m.model, "ArmR", CFrame.Angles(math.rad(100), 0, math.rad(20)), 0.2)
				S.say(m.model, OOPS[i], OCOL[i], 0.6)
				local a = math.random() * math.pi * 2
				local Q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + math.random() * 3))
				S.warn(Q, 2.2, 0.6, OCOL[i])
				local from = G.pos(m) + UP * 4
				local note = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = OCOL[i], neon = true, cf = CFrame.new(from), life = 0.75 })
				S.fly(note, from, Q + UP, 0.6, 4, function()
					S.show("label", Q + UP * 3, { tx = OOPS[i], c = OCOL[i], size = 0.6 })
					S.show("props", Q + UP, { c = OCOL[i], n = 4, mode = "ball" })
					if S.alive(rec) and m.alive then
						S.hit(m, Q, 2.2, 1.5 * k, { knock = 6, fx = item.fx, bag = rec })
					end
				end)
			end, "orchestra stonata")
		end
		-- la bacchetta del direttore sopra la banda
		local B = G.pos(me) + UP * 7
		local stand = S.part({ size = Vector3.new(2.4, 0.2, 1.6), color = Color3.fromRGB(40, 40, 45), mat = "Metal", transp = 1, life = 2.8 })
		local baton = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.18, 0.18), color = WHITE, transp = 1, life = 2.8 })
		local st = { ang = 0.3, on = true }
		S.loop(function()
			if not (st.on and baton.Parent) then
				return false
			end
			stand.CFrame = CFrame.new(B) * CFrame.Angles(0.5, 0, 0)
			baton.CFrame = CFrame.new(B + UP * 0.8) * CFrame.Angles(0, 0, st.ang) * CFrame.new(1.1, 0, 0)
			return S.alive(rec)
		end, 2.8)
		S.seq({
			{ 0.95, function()
				stand.Transparency = 0
				baton.Transparency = 0
				for j = 0, 2 do
					G.after(j * 0.17, function()
						S.anim(0.12, function(a)
							st.ang = 0.3 - math.sin(a * math.pi) * 0.5
						end)
						S.show("label", B + UP * 2, { tx = "TIC", c = WHITE, size = 0.5 })
					end, "orchestra tic")
				end
				S.warn(P, 4.2, 1.05, c)
			end },
			{ 1.5, function()
				S.show("glyphs", P + UP * 5, { tx = "...", c = WHITE, n = 3, mode = "rise" })
				S.say(P + UP * 8, "SILENZIO...", WHITE, 0.5)
				S.anim(0.4, function(a)
					st.ang = 0.3 + 1.1 * S.ease.out(a)
				end)
			end },
			{ 2.0, function()
				S.anim(0.1, function(a)
					st.ang = 1.4 - 1.9 * a
				end)
				if not S.alive(rec) then
					return
				end
				for i = 1, #band do
					local m = band[i]
					if m.alive and m.model and m.model.Parent then
						S.pose(m.model, "ArmL", CFrame.Angles(math.rad(150), 0, math.rad(-20)), 0.15)
						S.pose(m.model, "ArmR", CFrame.Angles(math.rad(150), 0, math.rad(20)), 0.15)
						S.fx("line", { big = true, c = OCOL[i] or c, from = G.pos(m) + UP * 3, to = P + UP * 2, w = 0.8 })
					end
				end
				S.show("label", P + UP * 8, { tx = "FORTISSIMO!", c = c, size = 1.4 })
				S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
				if me.alive then
					S.hit(me, P, 4.2, 9 * k, { knock = 20, up = 8, stun = 0.5, fx = item.fx, bag = rec })
				end
			end },
			{ 2.6, function()
				st.on = false
				S.fade(stand, 0.2)
				S.fade(baton, 0.2)
				rec.orcBusy = nil
				for i = 1, #band do
					local m = band[i].model
					if m and m.Parent then
						S.pose(m, "ArmL", CFrame.new(), 0.3)
						S.pose(m, "ArmR", CFrame.new(), 0.3)
					end
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.orcN = (rec.orcN or 0) + 1
			u.special = {
				every = 8,
				range = 32,
				pause = 2.7,
				next = G.now() + 0.6 + (rec.orcN - 1) * 3,
				fn = function(me, t)
					return concert(me, t, rec)
				end,
			}
		end,
	}
end
