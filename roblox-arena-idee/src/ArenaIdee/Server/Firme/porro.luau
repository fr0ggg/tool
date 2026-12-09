-- PORRO (stella J, melee): le girate a 360 gradi restano. Al primo colpo e poi ogni quarto pianti il porro
-- per terra davanti a te ("PIANTATO!"): spuntano le radici pelose e il porro cresce GIGANTE, alto come un
-- albero, ondeggiando. A terra si segna la sua corsia fino al nemico, "OCCHIO SOTTO!"... e il porro crolla
-- lungo disteso come un tronco tagliato: "TONF!". Le sue foglie si aprono a ventaglio e restano a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 225)
	local GREEN = Color3.fromRGB(110, 190, 70)
	local ROOT = Color3.fromRGB(215, 200, 160)

	local function timber(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local base = S.ground(G.pos(u) + d * 2.5)
		local L = 17 * sz
		local W = 2.2 * sz
		local stalk = S.part({ shape = "Cylinder", size = Vector3.new(1, W, W), color = cW, mat = "SmoothPlastic", life = 3.4 })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(1, W * 0.9, W * 0.9), color = cG, mat = "SmoothPlastic", life = 3.4 })
		local leaf = {}
		for i = 1, 3 do
			leaf[i] = S.part({ size = Vector3.new(0.25, W * 0.8, 1), color = cG, life = 3.4 })
		end
		-- radici pelose
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			local off = Vector3.new(math.cos(a), 0, math.sin(a)) * W * 0.6
			S.part({ size = Vector3.new(0.15, 0.15, 1.4), color = ROOT, life = 3.2, cf = CFrame.lookAt(base + off + UP * 0.1, base + off * 2 + UP * 0.1) })
		end
		local st = { grow = 0, th = 0, sway = 0, fan = 0.2 }
		S.loop(function(dt, t)
			if not stalk.Parent then
				return false
			end
			local th = st.th + math.sin(t * 5) * 0.05 * st.sway
			local v = UP * math.cos(th) + d * math.sin(th)
			local len = L * st.grow
			local wl = len * 0.4
			local gl = len * 0.6
			local rot = CFrame.Angles(0, math.pi / 2, 0)
			local m1 = base + v * (wl / 2)
			stalk.Size = Vector3.new(math.max(wl, 0.1), W, W)
			stalk.CFrame = CFrame.lookAt(m1, m1 + v) * rot
			local m2 = base + v * (wl + gl / 2)
			top.Size = Vector3.new(math.max(gl, 0.1), W * 0.9, W * 0.9)
			top.CFrame = CFrame.lookAt(m2, m2 + v) * rot
			local tip = base + v * len
			for i = 1, 3 do
				local ll = 4 * sz * st.grow
				leaf[i].Size = Vector3.new(0.25, W * 0.8, math.max(ll, 0.1))
				local side = (i - 2) * st.fan
				leaf[i].CFrame = CFrame.lookAt(tip, tip + v) * CFrame.Angles(0, side, 0) * CFrame.new(0, 0, -ll / 2)
			end
			return true
		end, 3.4)
		S.say(base + UP * 3, "PIANTATO!", cG, 0.6)
		S.fx("uproot", { pos = base, r = 2 })
		local tip0
		S.seq({
			{ 0, function()
				S.anim(0.45, function(a)
					st.grow = S.ease.back(a)
				end)
			end },
			{ 0.45, function()
				st.sway = 1
				tip0 = S.ground(base + d * L)
				S.fx("line", { from = base + UP * 0.2, to = tip0 + UP * 0.2, c = c, w = W })
				S.warn(base:Lerp(tip0, 0.55), 3, 0.95, c)
				S.warn(tip0, 3, 0.95, c)
				S.say(base + UP * (L + 2), "OCCHIO SOTTO!", cG, 0.8)
			end },
			{ 1.0, function()
				st.sway = 0
				S.anim(0.4, function(a)
					st.th = a * a * (math.pi / 2 - 0.08)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", base:Lerp(tip0, 0.6) + UP * 5, { tx = "TONF!", c = cG, size = 1.4 })
					S.fx("quake", { pos = base:Lerp(tip0, 0.6), r = 6 })
					S.shake(base:Lerp(tip0, 0.6), 0.8)
					S.line(u, base + UP, tip0 + UP, W + 0.8, 11 * k, { knock = 18, up = 10, stun = 0.6, fx = item.fx, bag = w })
					S.anim(0.25, function(a)
						st.fan = 0.2 + 0.6 * S.ease.back(a)
					end)
					S.show("props", tip0 + UP, { c = cG, n = 5, mode = "wedge" })
				end)
			end },
			{ 2.6, function()
				S.fade(stalk, 0.5)
				S.fade(top, 0.5)
				for i = 1, 3 do
					S.fade(leaf[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.porroT or -10) < 3 then
				return
			end
			w.porroT = G.now()
			timber(ps, item, w)
		end,
	}
end
