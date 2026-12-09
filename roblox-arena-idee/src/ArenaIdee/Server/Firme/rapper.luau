-- RAPPER (stella G, arma): le rime a raffica restano. Al primo colpo e poi ogni 15 fai il MICROFONO A
-- LAZO: tieni il filo e fai roteare il microfono sopra la testa ("YO! YO!") mentre sotto il nemico si
-- accende il cerchio dorato. Poi lo lanci: il microfono lo colpisce in pieno ("TUNK!"), il filo gli si
-- avvolge attorno in tre anelli e lo blocca, e con uno strattone ("VIENI QUA!") lo tiri verso di te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local CORD = Color3.fromRGB(30, 30, 35)

	local function lasso(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 40)
		if not e then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local mic = S.model(item, { height = 1.5 })
		local cord = S.part({ size = Vector3.new(0.12, 0.12, 1), color = CORD, life = 2.6 })
		local mode, micPos, caught, rings = "spin", G.pos(u) + UP * 4, {}, {}
		S.remove(mic, 2.6)
		S.say(u.model, "YO! YO!", c, 0.8)
		S.loop(function(dt, t)
			if not (u.alive and u.root and mic.Parent) or t > 2.5 then
				S.remove(cord)
				for i = 1, #rings do
					S.remove(rings[i])
				end
				return false
			end
			local hand = G.pos(u) + UP * 2.5
			if mode == "spin" then
				micPos = hand + UP * 1.5 + Vector3.new(math.cos(t * 16), 0, math.sin(t * 16)) * 3.5
			elseif mode == "wrap" then
				local o = caught[1]
				if o and o.alive then
					micPos = G.pos(o) + UP * 1.5
					for i = 1, #rings do
						rings[i].CFrame = CFrame.new(G.pos(o) + UP * (i - 1.5)) * CFrame.Angles(0, t * 9 * (i % 2 == 0 and 1 or -1), math.pi / 2)
					end
				end
			end
			if mode == "spin" or mode == "wrap" then
				S.place(mic, CFrame.new(micPos))
			end
			local mp = S.cf(mic).Position
			cord.Size = Vector3.new(0.12, 0.12, math.max(0.2, (mp - hand).Magnitude))
			cord.CFrame = CFrame.lookAt((hand + mp) / 2, mp)
			return true
		end, 2.6)
		local P
		G.after(0.15, function()
			if not (u.alive and e.alive) then
				return
			end
			P = S.ground(G.pos(e))
			S.warn(P, 3.5, 0.75, c)
		end, "rapper avviso")
		G.after(0.9, function()
			if not (u.alive and P and mic.Parent) then
				return
			end
			mode = "throw"
			S.fly(mic, micPos, P + UP * 2, 0.22, 1, function()
				micPos = P + UP * 2
				if not u.alive then
					return
				end
				local n, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = w })
				S.show("label", P + UP * 5, { tx = n > 0 and "TUNK!" or "MANCATO!", c = c, size = 1.1 })
				for i = 1, #list do
					caught[#caught + 1] = list[i].u
				end
				if n > 0 then
					mode = "wrap"
					for i = 1, 3 do
						rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = CORD, life = 1.4 })
					end
				end
			end)
		end, "rapper lancio")
		G.after(1.75, function()
			mode = "back"
			for i = 1, #rings do
				S.remove(rings[i])
			end
			if not u.alive then
				return
			end
			if #caught > 0 then
				S.say(u.model, "VIENI QUA!", c, 0.7)
			end
			for i = 1, #caught do
				local o = caught[i]
				if o.alive then
					G.knock(o, G.flatDir(G.pos(o), G.pos(u)) * 55 + UP * 18)
					S.hitOne(u, o, 4 * k, { knock = 0, fx = item.fx, bag = w })
					S.show("sparkle", o, { c = c, n = 8 })
				end
			end
			if mic.Parent then
				S.fly(mic, micPos, G.pos(u) + UP * 2.5, 0.25, 1, function()
					S.remove(mic)
				end)
			end
		end, "rapper strattone")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 then
				return false
			end
			return lasso(ps, item, w)
		end,
	}
end
