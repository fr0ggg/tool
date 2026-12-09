-- LAMPADA FRONTALE (stella S, beam): il fascio di luce della lampada in fronte resta. In piu' la luce cade
-- per terra in un cerchio vicino al nemico e "PLIC PLIC PLIC": spuntano tre GIRASOLI che, appena vedono la
-- luce, la seguono con la faccia. Tu giri la testa, il cerchio di luce fa il giro attorno al nemico e i
-- girasoli gli vanno dietro allungando il collo... finche' la luce si ferma proprio su di lui (e' l'avviso):
-- "TUTTI ALLA LUCE!", tre testate di girasole una dopo l'altra, "TOC! TOC! TOC!". Poi "CLIC": luce spenta,
-- e i girasoli chinano la testa: "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 240, 150)
	local STEM = Color3.fromRGB(70, 150, 60)
	local PETAL = Color3.fromRGB(255, 205, 40)
	local SEED = Color3.fromRGB(110, 70, 35)
	local STEML = 7
	local TX = { "TOC!", "TOC!", "TOC!!" }

	local function shine(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cL = G.fxColor(item.fx, item.colors[2] or LIGHT)
		local P = S.ground(G.pos(e))
		local L = 3.7
		local spotP = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5, 5), color = cL, neon = true, transp = 0.45, life = L })
		local beam = S.part({ size = Vector3.new(0.6, 0.6, 1), color = cL, neon = true, transp = 0.65, life = L })
		local fl = {}
		for i = 1, 3 do
			local ang = (i - 1) * math.pi * 2 / 3 + 0.5
			local B = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5)
			fl[i] = {
				B = B,
				h = 0,
				lean = 0,
				bonk = 0,
				droop = 0,
				stem = S.part({ size = Vector3.new(0.5, 0.5, 1), color = STEM, mat = "Grass", life = L }),
				pet = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.8, 3.8), color = PETAL, life = L }),
				seed = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = SEED, mat = "Sand", life = L }),
			}
		end
		local st = { sp = P + Vector3.new(6, 0, 0), on = true, T = P }
		S.loop(function(dt, t)
			if not spotP.Parent then
				return false
			end
			local sp = st.sp
			spotP.CFrame = CFrame.new(sp + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			local head = G.pos(u) + UP * 1.6
			local bl = (sp - head).Magnitude
			beam.Size = Vector3.new(0.6, 0.6, bl)
			beam.CFrame = CFrame.lookAt(head:Lerp(sp, 0.5), sp)
			for i = 1, 3 do
				local f = fl[i]
				local goal = (f.bonk > 0) and st.T or sp
				local to = Vector3.new(goal.X - f.B.X, 0, goal.Z - f.B.Z)
				local dirF = (to.Magnitude > 0.1) and to.Unit or Vector3.new(0, 0, -1)
				local ang = 0.18 + f.lean + f.bonk * 0.62
				local Hp = f.B + (UP * math.cos(ang) + dirF * math.sin(ang)) * (f.h * STEML)
				f.stem.Size = Vector3.new(0.5, 0.5, math.max(0.2, f.h * STEML))
				f.stem.CFrame = CFrame.lookAt(f.B:Lerp(Hp, 0.5), Hp + dirF * 0.001)
				local look = goal + UP * (1 - f.droop * 9)
				if (look - Hp).Magnitude < 0.2 then
					look = Hp + dirF
				end
				local HC = CFrame.lookAt(Hp, look) * CFrame.Angles(0, math.pi / 2, 0)
				f.pet.CFrame = HC * CFrame.new(-0.05, 0, 0)
				f.seed.CFrame = HC * CFrame.new(0.15, 0, 0)
			end
			return u.alive
		end, L)
		S.say(u.model, "CLIC!", cL, 0.4)
		for i = 1, 3 do
			G.after(0.1 + i * 0.15, function()
				S.show("label", fl[i].B + UP * 3, { tx = "PLIC", c = STEM, size = 0.6 })
				S.anim(0.3, function(a)
					fl[i].h = S.ease.back(a)
				end)
			end, "lampada plic")
		end
		S.anim(0.95, function(a)
			local ang = a * math.pi * 2
			st.sp = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6
		end)
		S.seq({
			{ 0.95, function()
				if e.alive then
					st.T = S.ground(G.pos(e))
				end
				local s0 = st.sp
				S.anim(0.2, function(a)
					st.sp = s0:Lerp(st.T, a)
				end)
				S.warn(st.T, 3.6, 0.8, cL)
				S.say(st.T + UP * 8, "TUTTI ALLA LUCE!", PETAL, 0.8)
			end },
		})
		for i = 1, 3 do
			local T0 = 1.6 + (i - 1) * 0.25
			G.after(T0, function()
				local f = fl[i]
				S.anim(0.15, function(a)
					f.bonk = a * a
				end, function()
					if u.alive then
						S.show("label", st.T + UP * 6, { tx = TX[i], c = PETAL, size = 0.8 + i * 0.15 })
						S.hit(u, st.T, 3.6, ((i == 3) and 6 or 3) * k, { knock = 6, up = (i == 3) and 20 or 4, stun = 0.25, fx = item.fx, bag = w })
					end
					S.anim(0.25, function(a)
						f.bonk = 1 - a
					end)
				end)
			end, "lampada testata")
		end
		S.seq({
			{ 2.65, function()
				st.on = false
				spotP.Transparency = 1
				beam.Transparency = 1
				S.say(u.model, "CLIC!", cL, 0.4)
				S.say(P + UP * 7, "BUONANOTTE!", PETAL, 0.7)
				for i = 1, 3 do
					local f = fl[i]
					S.anim(0.4, function(a)
						f.droop = a
						f.lean = -0.1 * a
					end)
				end
			end },
			{ 3.25, function()
				for i = 1, 3 do
					S.fade(fl[i].stem, 0.3)
					S.fade(fl[i].pet, 0.3)
					S.fade(fl[i].seed, 0.3)
				end
				S.fade(spotP, 0.1)
				S.fade(beam, 0.1)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() - (w.lfT or -10) < 3.5 then
				return
			end
			w.lfT = G.now()
			G.after(0.1, function()
				shine(ps, item, w)
			end, "lampada_frontale")
		end,
	}
end
