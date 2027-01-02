-- PALETTA DELLA POLVERE (stella R, melee): la palettata che raccoglie il nemico come una briciola resta. Al
-- primo colpo e poi ogni quattro sotto il nemico si srotola un TAPPETO e lo scopino pigro ci spazza sotto la
-- polvere: "SOTTO IL TAPPETO!". Il bozzo cresce proprio sotto i suoi piedi (il cerchio avvisa), "BOING!", e
-- lo fa saltare. Allora la paletta gigante cala dall'alto e lo spiana: "PAM!". "PULITO... O QUASI."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUG = Color3.fromRGB(170, 60, 70)
	local FRINGE = Color3.fromRGB(240, 220, 160)
	local DUST = Color3.fromRGB(175, 170, 165)
	local STRAW = Color3.fromRGB(215, 180, 100)

	local function rug(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 35)
		if not (e and u.root) then
			return
		end
		w.palettaT = G.now() + 3.5
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cH = item.colors[2] or Color3.fromRGB(130, 130, 135)
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local base = CFrame.lookAt(P + UP * 0.12, P + UP * 0.12 + d)
		local mat = S.part({ size = Vector3.new(7, 0.2, 0.1), cf = base, color = RUG, mat = "Fabric", life = L })
		local fr = S.part({ size = Vector3.new(7.4, 0.12, 0.1), cf = base, color = FRINGE, mat = "Fabric", life = L })
		local bump = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(P), color = RUG, mat = "Fabric", life = L })
		-- lo scopino che spazza la polvere sotto il tappeto
		local B0 = P - side * 6
		local stick = S.part({ size = Vector3.new(0.3, 3, 0.3), color = cH, life = 1.8 })
		local brush = S.part({ size = Vector3.new(1.6, 0.8, 0.6), color = STRAW, mat = "Fabric", life = 1.8 })
		local dust = {}
		for i = 1, 3 do
			dust[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = CFrame.new(B0 + side * (i * 0.9) + d * (i - 2) + UP * 0.4), color = DUST, mat = "Fabric", life = 1.6 })
		end
		local st = { bx = -7.5, bump = 0.5, sq = 0 }
		S.loop(function(dt, t)
			if not mat.Parent then
				return false
			end
			if brush.Parent then
				local bp = P + side * st.bx + UP * 0.5
				local cf = CFrame.lookAt(bp, bp + side) * CFrame.Angles(0, math.sin(t * 22) * 0.5, 0)
				brush.CFrame = cf
				stick.CFrame = cf * CFrame.new(0, 1.3, -0.9) * CFrame.Angles(math.rad(-35), 0, 0)
			end
			local h = st.bump * (1 - 0.6 * st.sq)
			bump.Size = Vector3.new(st.bump * 1.3, h, st.bump * 1.3)
			bump.CFrame = CFrame.new(P + UP * (h * 0.25))
			return true
		end, L)
		S.anim(0.3, function(a)
			mat.Size = Vector3.new(7, 0.2, 6 * a + 0.1)
			fr.Size = Vector3.new(7.4, 0.12, 6.4 * a + 0.1)
		end)
		S.say(P + UP * 7, "SOTTO IL TAPPETO!", cP, 0.8)
		-- lo scopino spinge la polvere verso il bordo
		S.anim(0.7, function(a)
			st.bx = -7.5 + 4 * a
			for i = 1, 3 do
				if dust[i].Parent then
					local from = B0 + side * (i * 0.9) + d * (i - 2)
					dust[i].CFrame = CFrame.new(from:Lerp(P - side * 3.2 + d * (i - 2), a) + UP * 0.4)
				end
			end
		end, function()
			for i = 1, 3 do
				S.fade(dust[i], 0.15)
			end
			S.show("smoke", P - side * 3.5, { c = DUST, n = 3 })
			S.fade(stick, 0.3)
			S.fade(brush, 0.3)
		end)
		S.warn(P, 3.4, 0.7, c)
		S.seq({
			{ 0.75, function()
				S.anim(0.4, function(a)
					st.bump = 0.5 + 2.6 * S.ease.back(a)
				end)
			end },
			{ 1.15, function()
				S.show("label", P + UP * 5, { tx = "BOING!", c = cP, size = 1 })
				if u.alive then
					S.hit(u, P, 3.4, 5 * k, { knock = 2, up = 26, fx = item.fx, bag = bag })
				end
			end },
		})
		-- la paletta gigante cala e spiana il bozzo
		local pan, back, handle
		S.seq({
			{ 1.45, function()
				S.warn(P, 4, 0.7, c)
				pan = S.part({ size = Vector3.new(5, 0.25, 4.4), color = cP, life = 2 })
				back = S.part({ size = Vector3.new(5, 1.4, 0.25), color = cP, life = 2 })
				handle = S.part({ size = Vector3.new(0.5, 0.5, 3.2), color = cH, life = 2 })
				S.say(P + UP * 13, "E ORA...", cP, 0.6)
				S.anim(0.65, function(a)
					local p = P + UP * (14 - 6 * a)
					local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(math.rad(70 * (1 - a)), 0, 0)
					pan.CFrame = cf
					back.CFrame = cf * CFrame.new(0, 0.6, 2.2)
					handle.CFrame = cf * CFrame.new(0, 0.6, 3.9)
				end)
			end },
			{ 2.15, function()
				S.anim(0.12, function(a)
					local p = P + UP * (8 - 7.3 * a)
					local cf = CFrame.lookAt(p, p + d)
					pan.CFrame = cf
					back.CFrame = cf * CFrame.new(0, 0.6, 2.2)
					handle.CFrame = cf * CFrame.new(0, 0.6, 3.9)
				end, function()
					st.sq = 1
					S.show("label", P + UP * 6, { tx = "PAM!", c = cP, size = 1.4 })
					S.show("smoke", P + UP, { c = DUST, n = 6 })
					S.shake(P, 0.3)
					if u.alive then
						S.hit(u, P, 4, 9 * k, { knock = 35, stun = 0.4, fx = item.fx, bag = bag })
					end
				end)
			end },
			{ 2.6, function()
				S.say(P + UP * 5, "PULITO... O QUASI.", FRINGE, 0.7)
				for _, p in ipairs({ pan, back, handle, mat, fr, bump }) do
					if p and p.Parent then
						S.fade(p, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.palettaT or 0) then
				return
			end
			rug(ps, item, w)
		end,
	}
end
