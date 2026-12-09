-- CETRIOLO (stella F, arma): le fette normali restano. Al primo colpo e poi ogni sei, accanto al nemico
-- spunta dal terreno un CETRIOLO SCHIZZINO selvatico: una pianta rampicante con un cetriolino peloso appeso
-- che punta dritto su di lui (cerchio verde d'avviso). Il cetriolino si gonfia e trema, "GONFIA...
-- GONFIA...", poi "POP!": si stacca dal gambo e schizza indietro, sparando un ventaglio di semi
-- appiccicosi in faccia al nemico: "SCHIZZA!". Resta rallentato tra i semi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 110, 40)
	local LIGHT = Color3.fromRGB(190, 235, 150)
	local STEM = Color3.fromRGB(80, 140, 50)
	local SEED = Color3.fromRGB(240, 235, 190)

	local function squirt(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		if not foe then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or DARK
		local c2 = item.colors[2] or LIGHT
		local fxc = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(foe))
		local f = G.flatDir(G.pos(u), P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local Q = P + side * 4
		local aimDir = (P - Q).Unit
		local L = 2.4
		local stem = S.part({ size = Vector3.new(0.35, 0.2, 0.35), color = STEM, mat = "Grass", life = L })
		local leaves = {
			S.part({ size = Vector3.new(1.6, 0.1, 1.2), color = STEM, mat = "Grass", life = L }),
			S.part({ size = Vector3.new(1.4, 0.1, 1.1), color = STEM, mat = "Grass", life = L }),
		}
		local cuke = S.part({ shape = "Ball", size = Vector3.new(1, 1, 2), color = c1, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c2, life = L })
		-- grow = pianta che sale, sw = gonfiore, shot = cetriolino partito (spostamento all'indietro)
		local st = { grow = 0, sw = 0, shot = 0, wob = 0 }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local h = 3.2 * st.grow
			stem.Size = Vector3.new(0.35, math.max(0.2, h), 0.35)
			stem.CFrame = CFrame.new(Q + UP * (h / 2))
			leaves[1].CFrame = CFrame.new(Q + UP * (h * 0.5) + side * 0.6) * CFrame.Angles(0, 0.5, 0.4)
			leaves[2].CFrame = CFrame.new(Q + UP * (h * 0.75) - side * 0.6) * CFrame.Angles(0, -0.4, -0.4)
			local s = 1 + 0.7 * st.sw
			local jig = Vector3.new(math.sin(t * 45), 0, math.cos(t * 41)) * 0.12 * st.wob
			local cp = Q + UP * math.max(0.6, h - 0.6) + aimDir * (0.8 - st.shot * 6) + UP * (st.shot * 3) + jig
			cuke.Size = Vector3.new(s, s, 2 * s * st.grow + 0.1)
			cuke.CFrame = CFrame.lookAt(cp, cp + aimDir) * CFrame.Angles(st.shot * 6, 0, 0)
			tip.CFrame = CFrame.lookAt(cp, cp + aimDir) * CFrame.new(0, 0, -s * st.grow)
			return t < L
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.warn(P, 3.2, 0.95, fxc)
		S.say(Q + UP * 5, "CETRIOLO SCHIZZINO!", c2, 0.7)
		S.seq({
			{ 0.35, function()
				st.wob = 1
				S.say(Q + UP * 4.5, "GONFIA... GONFIA...", c2, 0.5)
				S.anim(0.55, function(a)
					st.sw = a
				end)
			end },
			{ 0.95, function()
				st.wob = 0
				st.sw = 0.3
				if not u.alive then
					return
				end
				local from = Q + UP * 2.6
				S.show("label", from + UP * 2, { tx = "POP!", c = c2, size = 1 })
				S.show("label", P + UP * 5, { tx = "SCHIZZA!", c = fxc, size = 1.3 })
				S.anim(0.4, function(a)
					st.shot = a
				end)
				for i = 1, 8 do
					local seed = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.5), color = SEED, life = 0.6 })
					local spread = side * ((i - 4.5) * 0.35) + UP * ((i % 3) * 0.6)
					S.fly(seed, from, P + UP * 2 + spread + aimDir * 2, 0.22, 0.5)
				end
				S.fx("cone", { c = c2, dir = aimDir, from = from, range = 8 })
				S.hit(u, P, 3.2, 9 * k, { knock = 18, up = 6, slow = 2, fx = item.fx, bag = w })
			end },
			{ 1.5, function()
				S.fade(stem, 0.4)
				S.fade(leaves[1], 0.4)
				S.fade(leaves[2], 0.4)
				S.fade(cuke, 0.3)
				S.fade(tip, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			squirt(ps, item, w)
		end,
	}
end
