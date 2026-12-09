-- IDROPULITRICE (stella I, beam): il getto che spinge via resta. Al primo uso e poi uno si' e uno no
-- sotto il nemico compare una chiazza di sporco marrone in tre strisce (l'avviso): "CHE SPORCO!". Il
-- getto la pulisce a zig-zag, una striscia alla volta, come un cortile: a ogni passata lo sporco sparisce,
-- sotto il pavimento brilla e chi c'e' sopra viene sballottato. Alla fine: "PULITO A SPECCHIO!" e via di schizzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(95, 70, 45)
	local WATER = Color3.fromRGB(120, 200, 255)
	local CLEAN = Color3.fromRGB(235, 245, 250)

	local function wash(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S2 = 5 * sz
		local rowW = S2 * 2 / 3
		local rows = {}
		for i = 1, 3 do
			local c = P + d * (S2 - rowW * (i - 0.5)) + UP * 0.06
			rows[i] = {
				c = c,
				dirt = S.part({ size = Vector3.new(S2 * 2, 0.1, rowW - 0.1), color = DIRT, mat = "Mud", life = 3.4, cf = CFrame.lookAt(c, c + d) }),
			}
		end
		local jet = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cW, neon = true, transp = 1, life = 3 })
		local st = { tip = nil }
		S.loop(function()
			if not jet.Parent then
				return false
			end
			if st.tip and u.root then
				local o = G.pos(u) + d * 1.5 + UP * 0.8
				jet.Transparency = 0.2
				jet.Size = Vector3.new(0.35, 0.35, (st.tip - o).Magnitude)
				jet.CFrame = CFrame.lookAt((o + st.tip) / 2, st.tip)
			else
				jet.Transparency = 1
			end
			return true
		end, 3)
		S.warn(P, S2, 0.8, DIRT)
		S.show("bubble", P + UP * 7, { tx = "CHE SPORCO!", c = DIRT })
		local function pass(i)
			G.after(0.8 + (i - 1) * 0.45, function()
				local r = rows[i]
				local sgn = (i % 2 == 1) and 1 or -1
				local a0, b0 = r.c - side * S2 * sgn + UP * 0.5, r.c + side * S2 * sgn + UP * 0.5
				local seen, last = {}, a0
				S.anim(0.35, function(a)
					local p = a0:Lerp(b0, a)
					st.tip = p
					if u.alive then
						S.sweep(u, last, p, rowW * 0.6, 4 * k, { knock = 8, fx = item.fx, bag = w }, seen)
					end
					last = p
				end, function()
					st.tip = nil
					if r.dirt.Parent then
						r.dirt.Color = CLEAN
						r.dirt.Material = Enum.Material.Glass
						S.fade(r.dirt, 0.9)
					end
				end)
				S.show("smoke", r.c + UP * 0.5, { c = cW, n = 3 })
				S.show("label", r.c + UP * 4, { tx = "FSSSH!", c = cW, size = 0.8 })
			end, "idropulitrice passata")
		end
		for i = 1, 3 do
			pass(i)
		end
		G.after(1.6, function()
			S.warn(P, S2 + 0.5, 0.6, CLEAN)
		end, "idropulitrice avviso")
		G.after(2.2, function()
			S.remove(jet)
			if not u.alive then
				return
			end
			S.show("sparkle", P + UP * 1, { c = CLEAN, n = 14 })
			S.show("label", P + UP * 6, { tx = "PULITO A SPECCHIO!", c = cW, size = 1.3 })
			S.hit(u, P, S2 + 0.5, 6 * k, { knock = 40, up = 7, fx = item.fx, bag = w })
		end, "idropulitrice fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			wash(ps, item, w)
		end,
	}
end
