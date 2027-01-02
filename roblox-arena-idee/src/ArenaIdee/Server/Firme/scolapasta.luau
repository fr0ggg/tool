-- SCOLAPASTA (stella H, buff): in testa ti fa da elmo come sempre. In piu' accanto a te si alza uno
-- scolapasta gigante pieno di spaghetti fumanti: "PROVA COTTURA!". Come fanno i cuochi, lancia gli spaghetti
-- uno alla volta contro il nemico (il cerchio e' l'avviso): "SPLAT!", gli restano attaccati addosso e lo
-- rallentano. Al terzo "AL DENTE!": e' incollato. Poi gli spaghetti si staccano tutti insieme: "E' COTTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(245, 215, 110)
	local STEAM = Color3.fromRGB(240, 240, 240)

	local function strain(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or Color3.fromRGB(200, 200, 210)
		local c = G.fxColor(item.fx, PASTA)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local col = S.model(item, { height = 2.6 * sz })
		S.remove(col, L)
		local st = { tilt = 0 }
		S.loop(function(dt, t)
			if not (col.Parent and u.alive) then
				return false
			end
			local p = G.pos(u) + side * 3 + UP * (3.5 + math.sin(t * 5) * 0.3)
			-- a conca in alto, inclinato verso il nemico quando lancia
			S.place(col, CFrame.lookAt(p, p + d) * CFrame.Angles(math.pi - st.tilt, 0, 0))
			return true
		end, L)
		S.say(u.model, "PROVA COTTURA!", c, 0.8)
		S.show("smoke", G.pos(u) + side * 3 + UP * 5, { c = STEAM, n = 4 })
		S.warn(P, 3.4, 1.7, c)
		local stuck = {}
		local function fling(i)
			if not (u.alive and col.Parent) then
				return
			end
			S.anim(0.12, function(a)
				st.tilt = 0.7 * math.sin(a * math.pi)
			end)
			local from = G.pos(u) + side * 3 + UP * 4.5
			local yaw = i * 1.9
			local to = P + UP * (1.2 + i * 0.6)
			local nd = S.part({ size = Vector3.new(0.3, 0.3, 4.6), color = PASTA, life = L })
			stuck[i] = nd
			S.fly(nd, from, to, 0.35, 4, function()
				nd.CFrame = CFrame.new(to) * CFrame.Angles(0, yaw, 0.35 * (i - 2))
				if not u.alive then
					return
				end
				local big = (i == 3)
				S.show("label", P + UP * (4 + i), { tx = big and "AL DENTE!" or "SPLAT!", c = c, size = big and 1.3 or 0.9 })
				local _, list = S.hit(u, P, 3.4, (big and 6 or 3) * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				if big then
					for j = 1, #list do
						S.status(list[j].u, "glue", 1.2, 1, u)
					end
				end
			end)
		end
		S.seq({
			{ 0.55, function()
				fling(1)
			end },
			{ 0.95, function()
				fling(2)
			end },
			{ 1.35, function()
				fling(3)
			end },
			{ 1.75, function()
				S.warn(P, 3, 0.6, cS)
			end },
			{ 2.35, function()
				S.say(col, "E' COTTA!", cS, 0.6)
				S.show("smoke", P + UP * 2, { c = STEAM, n = 5 })
				if u.alive then
					S.hit(u, P, 3, 3 * k, { knock = 12, fx = item.fx, bag = bag })
				end
				for i = 1, 3 do
					local nd = stuck[i]
					if nd and nd.Parent then
						local a = i * 2.1
						S.fly(nd, nd.Position, P + Vector3.new(math.cos(a) * 5, 0.3, math.sin(a) * 5), 0.4, 3, nil, 1)
						S.fade(nd, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				strain(ps, item)
			end, "scolapasta")
		end,
	}
end
