-- PAD THAI (stella S, melee): le frustate di noodles appiccicosi restano. Al primo colpo e poi ogni quattro
-- arriva il CONDIMENTO: sopra il nemico compare uno spicchio di lime gigante che si strizza da solo,
-- "SPRIZZ! SPRIZZ! SPRIZZ!", e ogni goccia acidula che cade nel cerchio gli fa fare una smorfia ("ASPRO!") e
-- lo rallenta. Poi dall'alto rotola giu' una pioggia di arachidi tritate, "CRUNCH!", che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIND = Color3.fromRGB(70, 170, 60)
	local FLESH = Color3.fromRGB(205, 240, 140)
	local NUT = Color3.fromRGB(200, 150, 90)

	local function topping(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.padT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[2] or Color3.fromRGB(255, 160, 60)
		local c = G.fxColor(item.fx, RIND)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.6
		local rind = S.part({ shape = "Wedge", size = Vector3.new(1.6, 2.4, 4.2), color = RIND, life = L })
		local flesh = S.part({ shape = "Wedge", size = Vector3.new(1.7, 2, 3.6), color = FLESH, life = L })
		local st = { sq = 0 }
		local H = P + UP * 8
		S.loop(function(dt, tt)
			if not rind.Parent then
				return false
			end
			local cf = S.face(H, d) * CFrame.Angles(math.pi, 0, 0) * CFrame.Angles(0, 0, math.sin(tt * 3) * 0.1)
			local squeeze = 1 - 0.45 * st.sq
			rind.Size = Vector3.new(1.6 * squeeze, 2.4, 4.2)
			flesh.Size = Vector3.new(1.7 * squeeze, 2, 3.6)
			rind.CFrame = cf
			flesh.CFrame = cf * CFrame.new(0, -0.3, 0.1)
			return u.alive
		end, L)
		S.say(H + UP * 3, "UN PO' DI LIME?", RIND, 0.6)
		S.warn(P, 3, 1.2, c)
		local function drop(t0, last)
			G.after(t0, function()
				S.anim(0.08, function(a)
					st.sq = a
				end, function()
					S.anim(0.1, function(a)
						st.sq = 1 - a
					end)
				end)
				S.show("label", H + UP * 2, { tx = "SPRIZZ!", c = FLESH, size = 0.7 })
				local g = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = FLESH, transp = 0.2, life = 0.5 })
				S.fly(g, H - UP, P + UP * 4, 0.2, 0, function()
					if not u.alive then
						return
					end
					S.fx("pop", { c = FLESH, pos = P + UP * 3, r = 1.5 })
					local n, list = S.hit(u, P, 3, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
					if last and n > 0 then
						S.say(list[1].u.model or P + UP * 5, "ASPRO!", RIND, 0.6)
					end
				end)
			end, "pad thai goccia")
		end
		drop(0.45, false)
		drop(0.7, false)
		drop(0.95, true)
		S.seq({
			{ 1.0, function()
				S.warn(P, 3.6, 0.7, cN)
				S.say(P + UP * 9, "ARACHIDI!", NUT, 0.5)
			end },
			{ 1.2, function()
				for i = 1, 7 do
					local an = i * 0.9
					local off = Vector3.new(math.cos(an), 0, math.sin(an)) * (0.6 + (i % 3) * 0.8)
					local nut = S.part({ size = Vector3.new(0.7, 0.5, 0.6), color = (i % 2 == 0) and NUT or Color3.fromRGB(170, 115, 60), life = 1.4 })
					S.fly(nut, P + off + UP * 13, S.ground(P + off * 1.6) + UP * 0.3, 0.5, 0, nil, 2)
					S.fade(nut, 1.3)
				end
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = NUT, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3.6, 7 * k, { knock = 18, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.fade(rind, 0.3)
				S.fade(flesh, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.padT or 0) then
				return
			end
			G.after(0.1, function()
				topping(ps, item, w)
			end, "pad_thai")
		end,
	}
end
