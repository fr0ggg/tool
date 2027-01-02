-- BULLDOZER (stella E, arma di spinta): le spinte normali restano. Alla prima e poi ogni terza un bulldozer
-- in miniatura esce davanti a te: la lama si abbassa cigolando ("CRIIIK...") e a terra si stende una corsia
-- a strisce gialle e nere (l'avviso), con in fondo il cerchio dove finira' il cumulo. Poi spinge: chi e'
-- sulla corsia viene raccolto dalla lama e portato avanti, e in fondo tutto finisce in un cumulo di terra
-- che sale e scoppia "MUCCHIO!", lanciandoli per aria. Il bulldozer torna indietro col cicalino "BIP BIP".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 200, 30)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local DIRT = Color3.fromRGB(130, 90, 50)
	local LEN = 16

	local function doze(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local dir = S.dir(u, ps.aim)
		local A = S.ground(G.pos(u) + dir * 3)
		local B = S.ground(A + dir * LEN)
		item.ready = math.max(item.ready or 0, G.now() + 3)
		local dz = S.model(item, { height = 3 })
		S.place(dz, S.face(A, dir))
		S.remove(dz, 4)
		S.say(dz, "CRIIIK...", c, 0.8)
		-- la lama davanti: si abbassa piano
		local blade = S.part({ size = Vector3.new(4.5, 1.6, 0.4), color = item.colors[3] or Color3.fromRGB(150, 110, 70), mat = "Metal", life = 3.5 })
		local drop = 0
		local function bladeAt(pos)
			blade.CFrame = S.face(pos, dir) * CFrame.new(0, 2.2 - drop * 1.4, -2.6) * CFrame.Angles(-0.3 * drop, 0, 0)
		end
		bladeAt(A)
		S.anim(0.6, function(a)
			drop = a
			if blade.Parent then
				bladeAt(A)
			end
		end)
		-- la corsia a strisce e il cerchio del cumulo (avviso)
		for i = 0, 5 do
			S.part({ size = Vector3.new(4.5, 0.1, LEN / 6 * 0.5), cf = S.face(A:Lerp(B, (i + 0.5) / 6) + UP * 0.05, dir), color = (i % 2 == 0) and YELLOW or BLACK, neon = i % 2 == 0, life = 1.9 })
		end
		S.warn(B, 4, 1.9, DIRT)
		local caught, seen = {}, {}
		S.seq({
			{ 0.7, function()
				if not (u.alive and dz.Parent) then
					return
				end
				local last = (S.face(A, dir) * CFrame.new(0, 1, -2.6)).Position
				local tick = 0
				S.anim(1.2, function(a, dt)
					if not (u.alive and dz.Parent) then
						return
					end
					local p = A:Lerp(B - dir * 2.6, a)
					S.place(dz, S.face(p, dir) * CFrame.new(0, math.sin(a * 40) * 0.06, 0))
					bladeAt(p)
					local front = (S.face(p, dir) * CFrame.new(0, 1, -2.6)).Position
					local new = S.sweep(u, last, front, 2.6, 4 * k, { knock = 0, fx = item.fx, bag = w }, seen)
					for i = 1, #new do
						caught[#caught + 1] = new[i]
						S.say(dz, "CARICO!", c, 0.5)
					end
					last = front
					tick = tick + dt
					if tick > 0.2 then
						tick = 0
						for i = 1, #caught do
							G.knock(caught[i], dir * 30 + UP * 4)
						end
					end
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				-- il cumulo sale e scoppia
				local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DIRT, mat = "Ground", life = 2.5 })
				S.anim(0.25, function(a)
					if mound.Parent then
						local s = 1 + 6 * S.ease.back(a)
						mound.Size = Vector3.new(s * 1.2, s * 0.7, s * 1.2)
						mound.CFrame = CFrame.new(B)
					end
				end)
				S.fx("uproot", { pos = B, r = 4 })
				S.show("label", B + UP * 5, { tx = "MUCCHIO!", c = DIRT, size = 1.3 })
				S.show("props", B + UP * 2, { c = DIRT, n = 6 })
				S.hit(u, B, 4, 8 * k, { knock = 20, up = 45, fx = item.fx, bag = w })
				S.remove(mound, 2)
			end },
			{ 2.3, function()
				if not dz.Parent then
					return
				end
				S.say(dz, "BIP BIP BIP", YELLOW, 0.9)
				local from = S.cf(dz)
				S.anim(0.9, function(a)
					drop = 1 - a
					if dz.Parent then
						S.place(dz, from * CFrame.new(0, 0, a * 6))
						bladeAt((from * CFrame.new(0, 0, a * 6)).Position)
					end
				end, function()
					S.fade(dz, 0.3)
					S.fade(blade, 0.3)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return doze(ps, item, w)
		end,
	}
end
