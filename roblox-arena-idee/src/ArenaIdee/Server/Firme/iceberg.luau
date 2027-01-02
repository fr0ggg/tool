-- ICEBERG (stella E, sradicare): "CRACK!" il pavimento si spacca davanti a te e strappi un iceberg, che
-- sollevi sopra la testa. Sul nemico compare la sua ombra azzurra (l'avviso) che si allarga; poi lo scagli:
-- l'iceberg si frantuma all'impatto (chi c'e' sotto resta congelato) e quattro lastre di ghiaccio
-- scivolano via a raggiera. Chi ci mette piede sopra fa una gran pattinata ("SCIVOLO!") e si congela.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local DEEP = Color3.fromRGB(60, 150, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local ice = G.fxColor(item.fx, cols[1] or ICE)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local r = 6 * sz
		local base = S.ground(G.pos(u) + dir * 5)
		S.fx("uproot", { pos = base, r = 5 })
		S.show("label", base + UP * 4, { tx = "CRACK!", c = ice })
		local berg = S.model(item, { height = 5 * sz })
		S.remove(berg, 3)
		S.anim(0.5, function(a)
			if berg.Parent then
				S.place(berg, S.face(base + UP * (-5 + 5 * S.ease.out(a)), dir) * CFrame.Angles(0, 0, 0.3 * math.sin(a * 20) * (1 - a)))
			end
		end, function()
			if berg.Parent and u.alive then
				S.say(u.model, "HOOP!", ice, 0.6)
				S.fly(berg, base, G.pos(u) + UP * 5, 0.4, 2)
			end
		end)
		S.seq({ { 0.6, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			-- ombra azzurra sul bersaglio (bloccata qui)
			local e = S.enemy(u, 50)
			local land = S.ground(e and G.pos(e) or (G.pos(u) + dir * 20))
			S.warn(land, r, 1.2, DEEP)
			local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = DEEP, transp = 0.5, life = 1.3 })
			S.anim(1.2, function(a)
				if shadow.Parent then
					shadow.Size = Vector3.new(0.2, r * 2 * a, r * 2 * a)
					shadow.CFrame = CFrame.new(land + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
			S.seq({ { 0.6, function()
				if not (berg.Parent and u.alive) then
					return
				end
				S.say(u.model, "GELATO IN ARRIVO!", ice, 0.7)
				S.fly(berg, S.cf(berg).Position, land + UP * 2, 0.6, 7, function()
					S.remove(shadow)
					if not S.alive(rec) then
						return
					end
					S.fx("quake", { pos = land, r = r })
					S.fx("nova", { pos = land, r = r, c = ice })
					S.hit(u, land, r, 10 * k, { knock = 40, freeze = 1, fx = item.fx, bag = rec })
					pcall(G.Models.shatter, berg, land, 35)
					S.remove(berg, 1.5)
					-- quattro lastre che scivolano a raggiera
					local slabs = {}
					for i = 1, 4 do
						local ang = i * math.pi / 2 + math.pi / 4
						local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local to = S.ground(land + out * (r + 1))
						local p = S.part({ size = Vector3.new(4.5, 0.3, 3.5), color = ice, mat = "Ice", transp = 0.15, life = 4.5 })
						slabs[i] = { p = p, pos = to, seen = {} }
						S.anim(0.4, function(a)
							if p.Parent then
								p.CFrame = S.face(land:Lerp(to, S.ease.out(a)) + UP * 0.15, out)
							end
						end)
					end
					S.loop(function(_, tt)
						if not S.alive(rec) or tt > 4 then
							return false
						end
						if tt < 0.5 then
							return true
						end
						for i = 1, 4 do
							local sl = slabs[i]
							if sl.p.Parent then
								local list = S.targets(u.team, sl.pos, 2.5)
								for j = 1, #list do
									local t = list[j].u
									if not sl.seen[t] then
										sl.seen[t] = true
										local away = G.flatDir(land, G.pos(t))
										G.knock(t, away * 50 + UP * 6)
										S.hitOne(u, t, 3 * k, { knock = 0, freeze = 0.8, bag = rec })
										S.say(sl.pos + UP * 3, "SCIVOLO!", ice, 0.7)
									end
								end
							end
						end
						return true
					end, 5)
				end, 1)
			end } })
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
