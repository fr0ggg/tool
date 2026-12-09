-- AMEBA (stella G, evocazione): l'ameba afferra e inghiotte come sempre. Ogni tanto si ferma, trema
-- ("BLOB...") e allunga TRE PSEUDOPODI gelatinosi che si piantano a triangolo attorno al nemico (cerchio
-- d'avviso). Poi le tre punte si chiudono su di lui come una mano: "GLOMP!", resta appiccicato e viene
-- tirato verso l'ameba, che si gonfia tutta e poi lo risputa fuori con un grosso "BLURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(110, 220, 200)

	local function pods(rec, me, t)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or GOO
		local gc = G.fxColor(item.fx, c)
		local P = S.ground(G.pos(t))
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		local hh = math.clamp(me.height or 2.5, 1.5, 5)
		me.busy = true
		S.hold(me, 2.8)
		S.say(me.model, "BLOB...", c, 0.6)
		S.warn(P, R, 0.9, gc)
		local arms, tips = {}, {}
		for i = 1, 3 do
			arms[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.35, life = 2.2 })
			tips[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = item.colors[2] or c, mat = "Glass", transp = 0.2, life = 2.2 })
		end
		local reach, close = 0, 0
		S.loop(function(dt, tt)
			if not (me.alive and arms[1].Parent) then
				for i = 1, 3 do
					S.remove(arms[i])
					S.remove(tips[i])
				end
				return false
			end
			local root = G.pos(me) + UP * (hh * 0.4)
			for i = 1, 3 do
				local ang = i / 3 * math.pi * 2 + tt * 0.8
				local spot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * (1 - close * 0.85) + UP * 1.2
				local tip = root:Lerp(spot, S.ease.out(reach)) + UP * math.sin(tt * 9 + i) * 0.3 * (1 - close)
				local len = math.max(0.3, (tip - root).Magnitude)
				arms[i].Size = Vector3.new(len, 0.9 - close * 0.2, 0.9 - close * 0.2)
				arms[i].CFrame = CFrame.lookAt((root + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
				tips[i].CFrame = CFrame.new(tip)
			end
			return tt < 2.2
		end, 2.4)
		S.anim(0.5, function(a) reach = a end)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.15, function(a) close = a end)
				S.show("label", P + UP * 5, { tx = "GLOMP!", c = gc })
				local _, list = S.hit(me, P, R, 7 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				local mp = G.pos(me)
				for i = 1, #list do
					local v = list[i].u
					S.status(v, "glue", 1.2, 1, me)
					local d = G.flatDir(G.pos(v), mp)
					if d.Magnitude > 0.5 then
						G.knock(v, d * 40 + UP * 8)
					end
				end
			end },
			{ 1.2, function()
				S.anim(0.4, function(a) reach = 1 - a end)
				S.show("sparkle", G.pos(me) + UP * hh, { c = c, n = 8 })
			end },
			{ 1.5, function()
				if not me.alive then
					return
				end
				S.warn(G.pos(me), 5, 0.6, gc)
				S.say(me.model, "MMMH...", c, 0.5)
				-- la pancia che si gonfia: una bolla di gelatina attorno all'ameba
				local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.55, life = 0.8 })
				S.anim(0.6, function(a)
					if belly.Parent and me.alive then
						local d = hh * (1 + a * 0.9) + math.sin(a * 30) * 0.2
						belly.Size = Vector3.new(d, d, d)
						belly.CFrame = CFrame.new(G.pos(me) + UP * (hh * 0.3))
					end
				end, function()
					S.remove(belly)
				end)
			end },
			{ 2.1, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local mp = G.pos(me)
				S.fx("poof", { c = c, pos = mp + UP, r = 5 })
				S.show("label", mp + UP * (hh + 3), { tx = "BLURP!", c = gc })
				S.hit(me, mp, 5, 5 * k, { knock = 32, up = 14, fx = item.fx, bag = rec })
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 22,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					if me.busy or not (t and t.alive) then
						return false
					end
					return pods(rec, me, t)
				end,
			}
		end,
	}
end
