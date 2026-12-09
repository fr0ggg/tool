-- FALENA LUNA (stella N, move): plani piano piano con le ali verde pallido, come sempre. In piu' sopra il
-- nemico cala dal cielo una LUNA DI CARTONE appesa a un filo, come a teatro: "SI ALZA LA LUNA!". Una
-- grande falena luna ci vola sopra e si siede nella falce come su un'altalena. Si da' la spinta all'indietro
-- (il cerchio e' l'avviso) e poi giu': la luna passa rasoterra e spazza via il nemico, "DONDOLOOO!".
-- Alla fine luna e falena risalgono piano piano tra le quinte: "BUONANOTTE...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(250, 235, 160)
	local WING = Color3.fromRGB(190, 240, 170)
	local ROPE = Color3.fromRGB(235, 235, 235)
	local BODY = Color3.fromRGB(245, 245, 230)

	local function swing(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WING
		local cM = item.colors[2] or MOON
		local c = G.fxColor(item.fx, cW)
		local L = 4.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 12
		local pivot = P + UP * (R + 3)
		-- la falce: archetto di cartone a forma di sorriso
		local NS = 7
		local segs = {}
		for i = 1, NS do
			local f = math.abs((i - 1) / (NS - 1) - 0.5) * 2
			segs[i] = S.part({ size = Vector3.new(1 - 0.55 * f, 1.5, 0.5), color = cM, mat = "Cardboard", life = L })
		end
		local rope = S.part({ size = Vector3.new(0.12, 1, 0.12), color = ROPE, mat = "Fabric", life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.55, 0.55), color = BODY, mat = "Fabric", life = L })
		local wl = S.part({ size = Vector3.new(1.8, 0.08, 1.4), color = cW, mat = "Fabric", life = L })
		local wr = S.part({ size = Vector3.new(1.8, 0.08, 1.4), color = cW, mat = "Fabric", life = L })
		local tl = S.part({ size = Vector3.new(0.3, 0.06, 1.6), color = cW, mat = "Fabric", life = L })
		local tr = S.part({ size = Vector3.new(0.3, 0.06, 1.6), color = cW, mat = "Fabric", life = L })
		-- th = angolo dell'altalena, drop = quanto manca alla discesa, mp = falena in volo, seat = seduta
		local st = { th = 0, drop = 22, mp = G.pos(u) + UP * 4, seat = false, flap = 1 }
		S.loop(function(dt, t)
			if not rope.Parent then
				return false
			end
			local hang = d * math.sin(st.th) - UP * math.cos(st.th)
			local mpos = pivot + hang * R + UP * st.drop
			local up = -hang
			local M = CFrame.fromMatrix(mpos, side, up)
			for i = 1, NS do
				local a = math.rad(-165 + (i - 1) * 25)
				segs[i].CFrame = M * CFrame.Angles(0, 0, a) * CFrame.new(2.4, 0, 0)
			end
			local top = pivot + UP * st.drop
			rope.Size = Vector3.new(0.12, (top - mpos).Magnitude, 0.12)
			rope.CFrame = CFrame.lookAt((top + mpos) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0)
			local mcf
			if st.seat then
				mcf = M * CFrame.new(0, -1.7, 0)
				st.mp = mcf.Position
			else
				mcf = CFrame.lookAt(st.mp, st.mp + d)
			end
			local fl = math.sin(t * 14 * st.flap) * 0.6
			body.CFrame = mcf * CFrame.Angles(0, math.pi / 2, 0)
			wl.CFrame = mcf * CFrame.Angles(0, 0, fl) * CFrame.new(-1, 0, 0)
			wr.CFrame = mcf * CFrame.Angles(0, 0, -fl) * CFrame.new(1, 0, 0)
			tl.CFrame = mcf * CFrame.new(-0.4, -0.1, 1.4) * CFrame.Angles(0.3, 0, 0)
			tr.CFrame = mcf * CFrame.new(0.4, -0.1, 1.4) * CFrame.Angles(0.3, 0, 0)
			return u.alive
		end, L)
		-- la luna cala come una scenografia
		S.anim(0.6, function(a)
			st.drop = 22 * (1 - S.ease.out(a))
		end)
		S.say(P + UP * 9, "SI ALZA LA LUNA!", cM, 0.8)
		local m0 = st.mp
		S.anim(0.6, function(a)
			local goal = pivot - UP * (R - 0.7)
			st.mp = m0:Lerp(goal, a) + UP * math.sin(a * math.pi) * 3
		end, function()
			st.seat = true
			st.flap = 0.4
		end)
		-- spinta all'indietro: il cerchio avvisa dove passera'
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.warn(P, 4, 1.35, c)
			S.say(P + UP * 7, "UNA BELLA SPINTA...", cW, 0.7)
			S.anim(0.85, function(a)
				st.th = -math.rad(70) * S.ease.inOut(a)
			end)
		end, "luna spinta")
		G.after(1.75, function()
			if not u.alive then
				return
			end
			local seen = {}
			local prev = pivot + (d * math.sin(st.th) - UP * math.cos(st.th)) * R
			S.anim(0.55, function(a)
				st.th = math.rad(-70 + 140 * S.ease.inOut(a))
				local now = pivot + (d * math.sin(st.th) - UP * math.cos(st.th)) * R
				local got = S.sweep(u, prev, now, 3.6, 12 * k, { knock = 45, up = 12, fx = item.fx, bag = bag }, seen)
				if #got > 0 then
					S.show("label", now + UP * 3, { tx = "DONDOLOOO!", c = cM, size = 1.2 })
					S.show("sparkle", now, { c = cM, n = 14, r = 3 })
				end
				prev = now
			end, function()
				S.anim(0.7, function(a)
					st.th = math.rad(70) * math.cos(a * math.pi) * (1 - a * 0.6)
				end)
			end)
		end, "luna dondolo")
		-- risale tra le quinte
		G.after(3.3, function()
			S.say(P + UP * 8, "BUONANOTTE...", cW, 0.8)
			S.anim(0.9, function(a)
				st.drop = 22 * a * a
			end)
		end, "luna via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				swing(ps, item)
			end, "falena_luna")
		end,
	}
end
