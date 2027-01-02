-- EDAMAME (stella S, shoot): le raffiche di fagioli verdi restano. Al primo tiro e poi ogni cinque, accanto
-- al nemico atterra un BACCELLO gigante che si gonfia: "STRIZZA... STRIZZA...". Poi "POP! POP! POP!": i tre
-- fagioloni saltano fuori uno alla volta e gli piovono attorno e addosso (un cerchio per ognuno). Alla fine
-- i due di fianco rotolano verso il centro e fanno "TOC-TOC!" con quello in mezzo, sbalzandolo in aria, e
-- tornano tutti a casa nel baccello: "DI NUOVO IN TRE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POD = Color3.fromRGB(110, 170, 70)
	local BEAN = Color3.fromRGB(170, 220, 110)
	local BLACK = Color3.fromRGB(25, 30, 25)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.edamameT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BEAN
		local cP = item.colors[2] or POD
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(P - d * 6)
		local spots = { P + side * 3.2, P - side * 3.2, P }
		local L = 3.3
		local pod = S.part({ shape = "Ball", size = Vector3.new(7, 2, 2.4), color = cP, mat = "SmoothPlastic", life = L })
		local beans, eyes, home = {}, {}, {}
		for i = 1, 3 do
			beans[i] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cB, life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK, life = L })
		end
		-- pos[i] = dove sta il fagiolo (nil = dentro il baccello), swell = gonfiore, y = caduta
		local st = { y = 12, swell = 0, pos = {} }
		S.loop(function(dt, t)
			if not pod.Parent then
				return false
			end
			local pc = C + UP * (1.2 + st.y)
			local cf = CFrame.lookAt(pc, pc + d) * CFrame.Angles(0, math.pi / 2, 0)
			local jig = math.sin(t * 40) * 0.12 * st.swell
			pod.CFrame = cf * CFrame.new(jig, 0, 0)
			pod.Size = Vector3.new(7, 2 + st.swell * 0.6, 2.4 + st.swell * 0.6)
			for i = 1, 3 do
				home[i] = (cf * CFrame.new((i - 2) * 2.1, 0.5 + st.swell * 0.3, 0)).Position
				local p = st.pos[i] or home[i]
				local s = 1.8 + (st.pos[i] and 0 or st.swell * 0.4)
				beans[i].Size = Vector3.new(s, s, s)
				beans[i].CFrame = CFrame.new(p)
				eyes[i].CFrame = CFrame.new(p + UP * 0.35 - d * s * 0.45)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 12 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = C, r = 2 })
		end)
		S.seq({
			{ 0.35, function()
				S.say(C + UP * 5, "STRIZZA... STRIZZA...", cP, 0.7)
				S.anim(0.5, function(a)
					st.swell = a
				end)
			end },
		})
		for i = 1, 3 do
			local t0 = 0.85 + (i - 1) * 0.3
			S.seq({
				{ t0 - 0.4, function()
					S.warn(spots[i], 2.8, 0.85, c)
				end },
				{ t0, function()
					local from = home[i]
					S.show("label", from + UP * 3, { tx = "POP!", c = cB, size = 0.8 })
					S.anim(0.45, function(a)
						st.pos[i] = from:Lerp(spots[i] + UP * 0.9, a) + UP * (6 * math.sin(a * math.pi))
					end, function()
						if u.alive then
							S.hit(u, spots[i], 2.8, 4 * k, { knock = 6, fx = item.fx, bag = bag })
						end
					end)
					if i == 3 then
						st.swell = 0
					end
				end },
			})
		end
		S.seq({
			{ 2.0, function()
				S.warn(P, 3.5, 0.6, c)
				S.say(P + UP * 5, "TOC-TOC!", cB, 0.6)
				for i = 1, 2 do
					local from = st.pos[i] or home[i]
					S.anim(0.55, function(a)
						st.pos[i] = from:Lerp(P + UP * 0.9 + (from - P - UP * 0.9) * 0.4, a * a)
					end)
				end
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP, { c = cB, r = 5 })
				S.hit(u, P, 3.5, 7 * k, { knock = 8, up = 22, fx = item.fx, bag = bag })
				S.say(pod, "DI NUOVO IN TRE!", cP, 0.6)
				for i = 1, 3 do
					local from = st.pos[i] or home[i]
					S.anim(0.4, function(a)
						st.pos[i] = from:Lerp(home[i], a) + UP * (4 * math.sin(a * math.pi))
					end, function()
						st.pos[i] = nil
					end)
				end
			end },
			{ 3.05, function()
				S.fade(pod, 0.25)
				for i = 1, 3 do
					S.fade(beans[i], 0.25)
					S.fade(eyes[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.edamameT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
