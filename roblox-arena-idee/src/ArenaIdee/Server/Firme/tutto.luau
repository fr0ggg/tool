-- TUTTO (stella T, shoot): spari un po' di tutto in tutte le direzioni, come sempre. Al primo colpo e poi
-- ogni cinque arriva TUTTO INSIEME: attorno al nemico si mette a girare una giostra di cose che non
-- c'entrano niente tra loro, una paperella, una sedia, un ombrello, una sveglia e una scarpa: "C'E' DI
-- TUTTO!". Il giro si stringe sempre di piu' (il cerchio e' l'avviso) finche' "TUTTO INSIEME!": gli
-- arrivano addosso tutte in un colpo solo e poi schizzano via in ogni direzione, "...E ANCHE DI PIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STUFF = {
		{ "toy", "duck", Color3.fromRGB(255, 220, 50), Color3.fromRGB(255, 140, 30), 1.6 },
		{ "chair", "", Color3.fromRGB(200, 60, 60), Color3.fromRGB(140, 90, 50), 2.6 },
		{ "umbrella", "", Color3.fromRGB(60, 140, 240), Color3.fromRGB(240, 240, 240), 2.6 },
		{ "clock", "", Color3.fromRGB(240, 240, 230), Color3.fromRGB(230, 60, 60), 1.8 },
		{ "shoe", "sneaker", Color3.fromRGB(120, 220, 120), Color3.fromRGB(250, 250, 250), 1.4 },
	}

	local function go(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 120, 200))
		local P = S.ground(G.pos(e))
		local n = #STUFF
		local props = {}
		for i = 1, n do
			local s = STUFF[i]
			local ok, m = pcall(S.prop, s[1], s[2], { s[3], s[4] }, s[5])
			if ok and m then
				props[i] = m
				S.remove(m, 2.4)
			end
		end
		local st = { r = 11, spin = 0, on = true }
		S.loop(function(dt, t)
			if not st.on then
				return false
			end
			st.spin = st.spin + dt * (2 + (11 - st.r) * 0.6)
			for i = 1, n do
				local m = props[i]
				if m and m.Parent then
					local a = st.spin + (i / n) * math.pi * 2
					local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (2.5 + math.sin(t * 6 + i) * 0.6)
					S.place(m, CFrame.lookAt(p, P + UP * 2.5) * CFrame.Angles(0, t * 3 + i, 0))
				end
			end
			return u.alive
		end, 1.6)
		S.say(P + UP * 7, "C'E' DI TUTTO!", c, 0.8)
		S.warn(P, 4, 1.3, c)
		S.anim(1.3, function(a)
			st.r = 11 - 8.5 * a * a
		end)
		S.seq({
			{ 1.35, function()
				st.on = false
				if not u.alive then
					return
				end
				S.hit(u, P, 4, 8 * k, { knock = 15, up = 18, fx = item.fx, bag = w })
				S.show("label", P + UP * 6, { tx = "TUTTO INSIEME!", c = c, size = 1.3 })
				S.fx("pop", { c = c, pos = P + UP * 2.5, r = 4 })
				S.shake(P, 1.5)
				for i = 1, n do
					local m = props[i]
					if m and m.Parent then
						local a = (i / n) * math.pi * 2
						local from = S.cf(m).Position
						local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 16
						S.fly(m, from, to, 0.6, 6)
					end
				end
			end },
			{ 1.8, function()
				S.say(P + UP * 6, "...E ANCHE DI PIU'!", c, 0.6)
				for i = 1, n do
					if props[i] and props[i].Parent then
						S.fade(props[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.ttT or -10) < 2.5 then
				return
			end
			w.ttT = G.now()
			G.after(0.1, function()
				go(ps, item, w)
			end, "tutto")
		end,
	}
end
