-- CONTORSIONISTA (stella I, transform): ti pieghi come un elastico e i colpi ti passano attraverso, come
-- sempre. In piu' le tue BRACCIA DI GOMMA si allungano verso il nemico come due lunghe molle colorate e gli
-- girano attorno (il cerchio a terra avvisa): "MI ANNODO...". Il nodo si stringe, "STRIZZ!", e lui resta
-- impacciato e lento. Poi tiri forte: le braccia si srotolano di colpo, "SNODO!", e lui parte girando come
-- una trottola mentre le tue braccia tornano a posto con uno "SDENG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local VIOLET = Color3.fromRGB(150, 80, 220)
	local N = 9

	local function stretch(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or PINK, item.colors[2] or VIOLET }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local R = 4
		local arms = {}
		for s = 1, 2 do
			arms[s] = {}
			for i = 1, N do
				arms[s][i] = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = cols[(i + s) % 2 + 1], transp = 0.05, life = 3.4 })
			end
		end
		-- reach: quanto e' lungo il braccio (0..1); wrap: quanto e' avvolto (0..1); tight: stretta
		local st = { reach = 0, wrap = 0, tight = 0, spin = 0 }
		S.loop(function(dt, t)
			if not (arms[1][1].Parent and u.alive and u.root) then
				return false
			end
			st.spin = st.spin + dt * (1 + st.tight * 5)
			local side = u.root.CFrame.RightVector
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local sh = u.root.Position + UP * 1.3 + side * sg * 0.9
				for i = 1, N do
					local f = i / N
					local p
					if f <= 0.5 or st.wrap <= 0.01 then
						-- tratto teso: dalla spalla al bordo del cerchio, con un'onda da molla
						local g = math.min(1, f / 0.5) * st.reach
						local edge = P + G.flatDir(P, sh) * R * 0.8 + UP * 1
						p = sh:Lerp(edge, g) + UP * math.sin(f * 12 + t * 10) * 0.35 * (1 - st.tight)
					else
						-- tratto avvolto: spirale attorno al nemico
						local w = (f - 0.5) / 0.5
						local ed = G.flatDir(P, sh)
						local a = math.atan2(ed.Z, ed.X) + sg * (w * math.pi * 2 * st.wrap + st.spin)
						local r = (R - st.tight * 2.4) * (0.8 + 0.2 * w)
						p = P + Vector3.new(math.cos(a) * r, 1 + w * 2.6 + (s - 1) * 0.5, math.sin(a) * r)
					end
					arms[s][i].Position = p
				end
			end
			return t < 3.3
		end, 3.4)
		S.say(u.model, "MI ANNODO...", cols[1], 0.8)
		S.anim(0.4, function(a)
			st.reach = S.ease.out(a)
		end, function()
			S.anim(0.4, function(a)
				st.wrap = a
			end)
		end)
		S.warn(P, R, 1.1, c)
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.tight = a
				end)
				S.show("label", P + UP * 6, { tx = "STRIZZ!", c = cols[1], size = 1 })
				S.hit(u, P, R, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(P, R, 0.8, cols[2])
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.wrap = 1 - a
					st.tight = 1 - a
				end, function()
					S.anim(0.3, function(a)
						st.reach = 1 - S.ease.back(a) * 0.98
					end)
				end)
				S.show("label", P + UP * 7, { tx = "SNODO!", c = c, size = 1.3 })
				S.show("ring", P + UP, { c = cols[2], r = R + 1, n = 2 })
				local _, list = S.hit(u, P, R, 8 * k, { knock = 26, up = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
			end },
			{ 2.5, function()
				if u.alive and u.model then
					S.say(u.model, "SDENG!", cols[2], 0.6)
				end
				for s = 1, 2 do
					for i = 1, N do
						S.fade(arms[s][i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stretch(ps, item)
		end,
	}
end
