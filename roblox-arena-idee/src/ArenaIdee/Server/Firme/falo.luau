-- FALO' (stella G, potere): il fuoco che scotta resta. In piu' davanti a te le fiamme si alzano altissime e a
-- terra si allunga un'ombra gigante a forma di testa di lupo: striscia sul prato fino al nemico, gli spalanca
-- le fauci attorno (il cerchio d'avviso, "AUUU...") e "GNAM!", le richiude di colpo. Dalla bocca dell'ombra
-- schizzano scintille che bruciano, poi l'ombra si ritira nel fuoco e le fiamme tornano piccole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local LOG = Color3.fromRGB(110, 70, 40)
	local DARK = Color3.fromRGB(15, 12, 20)

	local function shadow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local fc = G.fxColor(item.fx, FIRE)
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local d0 = foe and G.flatDir(me, G.pos(foe)) or S.dir(u, ps.aim)
		local fire = S.ground(me + d0 * 3)
		-- mira bloccata subito: l'ombra va li' e il cerchio resta fermo
		local P = foe and foe.alive and S.ground(G.pos(foe)) or S.ground(fire + d0 * 14)
		local d = G.flatDir(fire, P)
		if (P - fire).Magnitude < 5 then
			P = S.ground(fire + d0 * 7)
			d = d0
		end
		local logs = {
			S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), cf = CFrame.new(fire + UP * 0.3) * CFrame.Angles(0, 0.6, 0), color = LOG, mat = "Wood", life = 3.2 }),
			S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), cf = CFrame.new(fire + UP * 0.3) * CFrame.Angles(0, -0.6, 0), color = LOG, mat = "Wood", life = 3.2 }),
		}
		local flames = {}
		for i = 1, 3 do
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = fc, neon = true, transp = 0.25, life = 3.2 })
		end
		local function flat(sz, col, tr)
			return S.part({ size = sz, color = col or DARK, transp = tr or 0.3, life = 3, shadow = false })
		end
		local neck = flat(Vector3.new(2.2, 0.06, 1))
		local skull = flat(Vector3.new(3.6, 0.07, 3))
		local earL = flat(Vector3.new(1, 0.07, 1.6))
		local earR = flat(Vector3.new(1, 0.07, 1.6))
		local jawU = flat(Vector3.new(2.6, 0.08, 3.6))
		local jawL = flat(Vector3.new(2.2, 0.08, 3.2))
		local eye = flat(Vector3.new(0.6, 0.09, 0.4), fc, 0)
		local heat, reach, gape = 0.4, 0, 0
		local headAt = P - d * 4.6
		S.loop(function(dt, t)
			if not neck.Parent then
				return false
			end
			for i = 1, 3 do
				local f = flames[i]
				if f.Parent then
					local s = 0.8 + heat * (1.4 + math.sin(t * 14 + i * 2) * 0.35)
					f.Size = Vector3.new(s, s * 1.8, s)
					f.CFrame = CFrame.new(fire + UP * (s * 0.8) + Vector3.new((i - 2) * 0.4, 0, 0))
				end
			end
			-- l'ombra a terra: il collo dal fuoco alla testa, testa, orecchie, fauci che si aprono
			local h = fire:Lerp(headAt, reach)
			local g = UP * 0.12
			local mid = (fire + h) / 2
			neck.Size = Vector3.new(2.2, 0.06, math.max(0.2, (h - fire).Magnitude))
			neck.CFrame = S.face(mid + g, d)
			local cf = S.face(h + g, d)
			local s = math.max(0.05, reach)
			skull.Size = Vector3.new(3.6, 0.07, 3) * s
			skull.CFrame = cf
			earL.CFrame = cf * CFrame.new(-1.3 * s, 0.01, 1.4 * s) * CFrame.Angles(0, 0.4, 0)
			earR.CFrame = cf * CFrame.new(1.3 * s, 0.01, 1.4 * s) * CFrame.Angles(0, -0.4, 0)
			eye.CFrame = cf * CFrame.new(0.8 * s, 0.02, -0.4 * s)
			local front = cf * CFrame.new(0, 0, -1.4 * s)
			jawU.CFrame = front * CFrame.Angles(0, gape, 0) * CFrame.new(-1 * s, 0.01, -1.8 * s)
			jawL.CFrame = front * CFrame.Angles(0, -gape, 0) * CFrame.new(1 * s, 0.02, -1.6 * s)
			return t < 3
		end, 3.1)
		S.show("smoke", fire + UP * 3, { c = Color3.fromRGB(80, 80, 80), n = 3 })
		S.anim(0.4, function(a)
			heat = 0.4 + a * 1.6
		end)
		S.say(flames[2], "CRAC CRAC", fc, 0.6)
		-- 1) l'ombra striscia fino al nemico
		S.anim(0.75, function(a)
			reach = S.ease.out(a)
		end)
		S.warn(P, 3.5, 1.35, fc)
		S.seq({
			{ 0.75, function()
				S.say(skull, "AUUU...", Color3.fromRGB(200, 200, 220), 0.6)
				S.anim(0.3, function(a)
					gape = a * 0.65
				end)
			end },
			-- 2) GNAM! le fauci si chiudono sul cerchio
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.anim(0.08, function(a)
					gape = 0.65 * (1 - a)
				end)
				S.show("label", P + UP * 4, { tx = "GNAM!", c = fc, size = 1.2 })
				S.show("sparkle", P + UP, { c = fc, n = 12 })
				S.hit(u, P, 3.5, 9 * k, { knock = 22, burn = 2, fx = item.fx, bag = bag })
			end },
			-- 3) l'ombra si ritira nel fuoco
			{ 1.8, function()
				S.anim(0.7, function(a)
					reach = 1 - a
					heat = 2 - a * 1.6
				end, function()
					S.remove(neck)
					for _, p in ipairs({ skull, earL, earR, jawU, jawL, eye }) do
						S.remove(p)
					end
					for i = 1, 3 do
						S.fade(flames[i], 0.3)
					end
					S.fade(logs[1], 0.4)
					S.fade(logs[2], 0.4)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shadow(ps, item)
		end,
	}
end
