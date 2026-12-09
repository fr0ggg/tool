-- BIDONE DEL LATTE (stella S, throw): il bidone che si rovescia sui nemici e a te ridà le forze resta. In piu'
-- accanto a te atterra un vecchio bidone d'alluminio che borbotta: "LATTE APPENA MUNTO... GIA' FORMAGGIO!". Il
-- coperchio salta via, "POP!", e vola oltre il nemico tirandosi dietro un lunghissimo FILO di formaggio fresco
-- che resta teso per terra (la striscia accesa e' l'avviso): "TIRA... TIRA...". Poi il filo si ritira di colpo
-- come un elastico, "BOIIING!", fa lo sgambetto a chi ci sta sopra e se lo trascina dietro. Il coperchio torna
-- al suo posto sul bidone: "CLONC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ALU = Color3.fromRGB(200, 205, 215)
	local CHEESE = Color3.fromRGB(252, 250, 238)
	local BLUE = Color3.fromRGB(120, 170, 230)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or ALU
		local c = G.fxColor(item.fx, BLUE)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = U + side * 3 + d * 2
		local Z = P + d * 5
		local L = 3.4
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.4, 2.4), color = cA, mat = "Metal", life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.4, 1.4), color = cA, mat = "Metal", life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.7, 1.7), color = cA, mat = "Metal", life = L })
		local hA = S.part({ size = Vector3.new(0.25, 0.7, 0.9), color = cA, mat = "Metal", life = L })
		local hB = S.part({ size = Vector3.new(0.25, 0.7, 0.9), color = cA, mat = "Metal", life = L })
		local rope = S.part({ size = Vector3.new(0.4, 0.4, 0.1), color = CHEESE, transp = 1, life = L })
		local M = A + UP * 4.3
		-- y = caduta, wob = borbottio, lidAt = coperchio in volo (nil = sul bidone)
		local st = { y = 10, wob = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local tilt = math.sin(t * 30) * 0.08 * st.wob
			local F = CFrame.new(A + UP * st.y) * CFrame.Angles(tilt, 0, tilt)
			body.CFrame = F * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			neck.CFrame = F * CFrame.new(0, 3.45, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hA.CFrame = F * CFrame.new(1.25, 2.6, 0)
			hB.CFrame = F * CFrame.new(-1.25, 2.6, 0)
			local top = A + UP * (st.y + 4.1)
			if st.lidAt then
				lid.CFrame = CFrame.new(st.lidAt) * CFrame.Angles(t * 8, 0, math.pi / 2)
				local a = top
				local b = st.lidAt
				local len = (b - a).Magnitude
				if len > 0.3 then
					rope.Transparency = 0
					local wig = math.sin(t * 25) * 0.15 * (st.tense or 0)
					rope.Size = Vector3.new(0.4, 0.4, len)
					rope.CFrame = CFrame.lookAt((a + b) / 2 + UP * wig, b)
				end
			else
				lid.CFrame = F * CFrame.new(0, 4.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
				rope.Transparency = 1
			end
			return true
		end, L)
		S.anim(0.25, function(a)
			st.y = 10 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = A, r = 2.5 })
			st.wob = 1
			S.say(M + UP, "LATTE APPENA MUNTO... GIA' FORMAGGIO!", cA, 0.8)
		end)
		S.seq({
			{ 0.7, function()
				st.wob = 0
				S.show("label", M + UP * 2, { tx = "POP!", c = CHEESE, size = 1 })
				st.lidAt = M
				local from = M
				S.anim(0.5, function(a)
					st.lidAt = from:Lerp(Z + UP * 0.5, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					S.fx("thud", { pos = Z, r = 1.5 })
				end)
			end },
			{ 1.2, function()
				st.tense = 1
				local mid = (A + Z) / 2
				S.part({ size = Vector3.new(3.5, 0.12, (Z - A).Magnitude), cf = CFrame.lookAt(mid + UP * 0.08, Z + UP * 0.08), color = c, neon = true, transp = 0.55, life = 1 })
				S.warn(P, 3.5, 0.95, c)
				S.say(Z + UP * 2, "TIRA... TIRA...", CHEESE, 0.7)
			end },
			{ 2.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.tense = 0
				S.show("label", P + UP * 4, { tx = "BOIIING!", c = CHEESE, size = 1.3 })
				local seen = {}
				local from = st.lidAt or Z
				local last = from
				local back = A + UP * 4.1
				S.anim(0.3, function(a)
					local now = from:Lerp(back, S.ease.inOut(a))
					st.lidAt = now
					if u.alive then
						S.sweep(u, Vector3.new(last.X, P.Y + 1.5, last.Z), Vector3.new(now.X, P.Y + 1.5, now.Z), 2.4, 8 * k, { knock = 24, up = 14, stun = 0.6, fx = item.fx, bag = rec }, seen)
					end
					last = now
				end, function()
					st.lidAt = nil
					S.show("label", M + UP * 2, { tx = "CLONC!", c = cA, size = 1 })
					S.fx("pop", { c = CHEESE, pos = M, r = 2 })
				end)
			end },
			{ 3.0, function()
				S.fade(body, 0.3)
				S.fade(neck, 0.3)
				S.fade(lid, 0.3)
				S.fade(hA, 0.3)
				S.fade(hB, 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "bidone_del_latte")
		end,
	}
end
