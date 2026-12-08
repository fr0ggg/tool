-- VENTO (stella C, arma di forza): le folate normali restano. Al primo soffio e poi ogni 3, la "FOLATA
-- VISIBILE": la corsia si accende per terra (l'avviso), poi passa una corrente di nastri bianchi che
-- si porta dietro foglie e un cappello che vola girando. Chi sta nella corsia viene alzato e fatto
-- roteare in aria come una foglia ("UUUH!"), poi ricade lontano con un tonfo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(230, 245, 255)
	local LEAF = Color3.fromRGB(110, 180, 70)
	local HAT = Color3.fromRGB(60, 50, 90)

	local function gust(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, AIR)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local len = 28
		local width = 4 * math.max(1, math.sqrt(item.size or 1))
		local base = G.pos(u)
		for i = 1, 4 do
			S.warn(S.ground(base + dir * (i * 6.5)), width, 0.5, c)
		end
		S.say(u.model, "FFFUUUH!", c, 0.7)
		S.seq({
			{ 0.5, function()
				if not (u.alive and u.root) then
					return
				end
				-- nastri, foglie e cappello che volano lungo la corsia
				local flyers = {}
				for i = 1, 3 do
					flyers[#flyers + 1] = { p = S.part({ size = Vector3.new(0.15, 0.6, 7), color = c, neon = true, transp = 0.5, life = 1.3 }), off = (i - 2) * 1.8, h = 1.5 + i, ribbon = true }
				end
				for i = 1, 5 do
					flyers[#flyers + 1] = { p = S.part({ size = Vector3.new(0.7, 0.1, 0.5), color = LEAF, life = 1.3 }), off = (math.random() - 0.5) * width * 2, h = 1 + math.random() * 4 }
				end
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.2, 2.2), color = HAT, life = 1.3 })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.3, 1.3), color = HAT, life = 1.3 })
				local caught = {}
				local list = {}
				S.anim(1.1, function(a)
					local front = base + dir * len * a
					for i = 1, #flyers do
						local f = flyers[i]
						local wob = math.sin(a * 12 + i) * 0.8
						local p = front - dir * (i % 3) + side * (f.off + wob) + UP * (f.h + math.sin(a * 9 + i))
						if f.ribbon then
							f.p.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, a * 6)
						else
							f.p.CFrame = CFrame.new(p) * CFrame.Angles(a * 20 + i, a * 15, 0)
						end
					end
					local hp = front + UP * (3 + math.sin(a * 10) * 1.5)
					brim.CFrame = CFrame.new(hp) * CFrame.Angles(a * 14, 0, math.pi / 2 + a * 9)
					top.CFrame = brim.CFrame * CFrame.new(0.7, 0, 0)
					for _, e in ipairs(G.targets(u.team, front, width + 1)) do
						local o = e.u
						if not caught[o] and math.abs((G.pos(o) - base):Dot(side)) <= width then
							caught[o] = true
							list[#list + 1] = o
							S.hitOne(u, o, 6 * k, { knock = 0, fx = item.fx, bag = w })
							S.status(o, "lift", 1.2, 1, u)
							G.knock(o, dir * 30 + UP * 45)
							S.say(G.pos(o) + UP * 3, "UUUH!", c, 0.9)
							S.show("smoke", o, { c = c, n = 5 })
						end
					end
				end, function()
					for i = 1, #flyers do
						S.fade(flyers[i].p, 0.3)
					end
					S.fade(brim, 0.3)
					S.fade(top, 0.3)
				end)
				-- la ricaduta, piu' in la'
				S.seq({
					{ 1.5, function()
						for i = 1, #list do
							local o = list[i]
							if o.alive and u.alive then
								S.hitOne(u, o, 4 * k, { knock = 10, bag = w })
								S.show("label", o, { tx = "TONF!", c = c, size = 0.7 })
							end
						end
					end },
				})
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
			return gust(ps, item, w)
		end,
	}
end
