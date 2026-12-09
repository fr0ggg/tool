-- SEGRETO (stella F, trappola): la piccola cassaforte grigia sussurra "psst... vieni qui..." e tira piano
-- verso di se' chi e' vicino. Poi lo sportello si apre: ne esce una cartella "TOP SECRET" che vola sopra
-- il nemico. Sotto di lui si disegna un rettangolo nero (avviso) e PLAF! una gigantesca striscia nera di
-- censura gli cade addosso ("CENSURATO!") e lo lascia incollato a terra; poi una seconda, di traverso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(15, 15, 18)
	local PAPER = Color3.fromRGB(230, 200, 130)
	local RED = Color3.fromRGB(210, 30, 30)

	local function bar(rec, u, p, v, wait, dmg, item)
		local half = v * 4.5
		-- l'avviso: il rettangolo nero disegnato a terra
		local mark = S.part({ size = Vector3.new(2.6, 0.08, 9), cf = CFrame.lookAt(p + UP * 0.05, p + UP * 0.05 + v), color = BLACK, transp = 0.6, life = wait + 0.1 })
		S.warn(p, 2.5, wait, BLACK)
		G.after(wait, function()
			S.remove(mark)
			if not (S.alive(rec) and u.alive) then
				return
			end
			local blk = S.part({ size = Vector3.new(2.6, 1.2, 9), color = BLACK, life = 2.2 })
			local cf = CFrame.lookAt(p, p + v)
			S.anim(0.15, function(a)
				blk.CFrame = cf + UP * (14 * (1 - a) + 0.6)
			end, function()
				S.show("label", p + UP * 3, { tx = "CENSURATO!", c = Color3.new(1, 1, 1), size = 1.2 })
				S.shake(p, 1)
				local hit = S.sweep(u, p - half + UP, p + half + UP, 1.5, dmg, { knock = 5, fx = item.fx, bag = rec }, {})
				for i = 1, #hit do
					S.status(hit[i], "glue", 1.2, 1, u)
				end
				G.after(1.3, function()
					S.fade(blk, 0.5)
				end, "segreto barra")
			end)
		end, "segreto cade")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local at = S.ground(spot or (G.pos(u) + dir * 6))
			local safe = S.model(item, { height = 2 })
			S.place(safe, S.face(at, -dir))
			S.remove(safe, 7)
			local door = S.lid(safe, { size = Vector3.new(1.6, 1.6, 0.2), pos = Vector3.new(0, 1, -1.05), hinge = Vector3.new(0.8, 0, 0), axis = "y", color = item.colors[1] or Color3.fromRGB(70, 70, 75) })
			S.fx("spawn", { c = PAPER, pos = at, r = 2 })
			S.say(safe, "psst... vieni qui...", PAPER, 1.2)
			-- il sussurro tira piano verso la cassaforte
			S.loop(function(dt, t)
				if t > 1.2 or not (S.alive(rec) and u.alive) then
					return false
				end
				local list = S.targets(u.team, at, 18)
				for i = 1, #list do
					local o = list[i].u
					G.pull(o, G.flatDir(G.pos(o), at) * 6 * dt)
				end
				return true
			end, 1.3)
			G.after(0.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				door:open(0.3, 100)
				local e = S.enemy(u, 40)
				local p = e and S.ground(G.pos(e)) or S.ground(at + dir * 8)
				local v = G.flatDir(at, p)
				local side = Vector3.new(-v.Z, 0, v.X)
				-- la cartella vola sopra il nemico
				local folder = S.part({ size = Vector3.new(1.4, 0.15, 1.8), color = PAPER, life = 3 })
				local stamp = S.part({ size = Vector3.new(1, 0.05, 0.3), color = RED, neon = true, life = 3 })
				S.fly(folder, at + UP * 1.5, p + UP * 6, 0.5, 2, function()
					S.say(folder, "TOP SECRET", RED, 1.6)
				end, 1)
				S.loop(function(dt, t)
					if t > 2.9 or not folder.Parent then
						return false
					end
					stamp.CFrame = folder.CFrame * CFrame.new(0, 0.1, 0)
					return true
				end, 3)
				bar(rec, u, p, side, 0.8, 9 * k, item)
				G.after(0.6, function()
					if S.alive(rec) then
						bar(rec, u, p, v, 0.7, 6 * k, item)
					end
				end, "segreto seconda")
				G.after(2.3, function()
					if folder.Parent then
						S.say(folder, "SHHH!", PAPER, 0.8)
						S.fade(folder, 0.5)
						S.fade(stamp, 0.5)
					end
					door:close(0.3)
				end, "segreto chiude")
			end, "segreto apre")
		end,
	}
end
