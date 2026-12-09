-- TRITADOCUMENTI (stella I, force): il risucchio resta. Al primo colpo e poi ogni tre, dietro al nemico sale
-- dal pavimento un tritadocumenti gigante coi rulli dentati che girano: "BRRRRR...". I fogli "RISERVATO"
-- gli volano attorno e vengono inghiottiti, poi "SCRITCH!" tira dentro anche lui. Un attimo dopo la
-- macchina lo risputa fuori tutto coperto di striscioline di carta ("STRISCIOLINE!"), lento e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(60, 60, 70)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local RED = Color3.fromRGB(230, 60, 50)

	local function shred(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BODY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local M = P + d * 4.5
		local box = S.part({ size = Vector3.new(7, 5, 3.5), color = item.colors[1] or BODY, mat = "Metal", life = 3.2 })
		local slot = S.part({ size = Vector3.new(6, 0.3, 0.6), color = RED, neon = true, life = 3.2 })
		local r1 = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.8, 0.8), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 3.2 })
		local r2 = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.8, 0.8), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 3.2 })
		local st = { rise = 0, roll = 0, speed = 6 }
		S.loop(function(dt, t)
			if not box.Parent or t > 3.1 then
				return false
			end
			st.roll = st.roll + dt * st.speed
			local base = M + UP * (2.5 - 5.2 * (1 - st.rise))
			local F = S.face(base, -d)
			box.CFrame = F
			slot.CFrame = F * CFrame.new(0, 2.55, 0)
			r1.CFrame = F * CFrame.new(0, 2.7, -0.45) * CFrame.Angles(st.roll, 0, 0)
			r2.CFrame = F * CFrame.new(0, 2.7, 0.45) * CFrame.Angles(-st.roll, 0, 0)
			return true
		end, 3.2)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(M + UP * 7, "BRRRRR...", RED, 0.9)
		S.warn(P, 4.5, 0.9, c)
		-- i fogli che volano dentro la fessura
		local side = Vector3.new(-d.Z, 0, d.X)
		for i = 1, 4 do
			local sheet = S.part({ size = Vector3.new(1.6, 0.08, 2.2), color = PAPER, life = 1.2 })
			if i == 1 then
				S.say(sheet, "RISERVATO", RED, 0.9)
			end
			local from = P + side * ((i - 2.5) * 3) + UP * 4
			S.fly(sheet, from, M + UP * 5.3, 0.6 + i * 0.07, 2, function()
				S.remove(sheet)
			end, 2)
		end
		S.seq({
			-- SCRITCH: lo tira dentro
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.speed = 22
				S.show("label", M + UP * 8, { tx = "SCRITCH!", c = RED, size = 1.1 })
				S.show("props", M + UP * 5.5, { mode = "wedge", c = PAPER, n = 8, size = 0.4 })
				S.hit(u, P - d * 3, 5, 7 * k, { knock = 22, stun = 0.8, fx = item.fx, bag = w })
			end },
			-- avviso: sta per risputarlo
			{ 1.6, function()
				if u.alive then
					S.warn(M, 5.5, 0.7, c)
					S.say(M + UP * 7, "GNAM... BLEAH!", RED, 0.7)
				end
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", M + UP * 8, { tx = "STRISCIOLINE!", c = PAPER, size = 1.2 })
				S.show("confetti", M + UP * 4, { c = PAPER, c2 = RED, n = 16 })
				local _, list = S.hit(u, M + d * 2.5, 6, 6 * k, { knock = 45, up = 10, slow = 2, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.7, function()
				st.speed = 3
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			shred(ps, item, w)
		end,
	}
end
