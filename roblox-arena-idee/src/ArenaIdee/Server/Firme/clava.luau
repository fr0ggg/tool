-- CLAVA (stella D, arma): i colpi normali restano. Al primo colpo e poi ogni 4 la clava si alza sopra
-- la testa e si gonfia fino a diventare enorme ("OOOH...!", cerchio davanti). Giu' di colpo: "TUNK!",
-- il terreno trema e chi e' nel cerchio salta stordito. Poi la clava fa "CRAC!" e si spezza in due:
-- il manico resta piantato a terra, la testa vola girando sul nemico piu' lontano (mirino sotto di lui).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)

	local function smash(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or WOOD
		local fxc = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local dir = S.dir(u, ps.aim)
		local R = 6 * sz
		local hitAt = S.ground(G.pos(u) + dir * 9 * sz)
		local L = 9 * sz
		item.ready = math.max(item.ready or 0, G.now() + 2)

		local club = S.prop("club", "club", { c, item.colors[2] or c }, 2)
		S.remove(club, 1.4)
		local ang = 0.4
		local function draw(scale)
			if not (club.Parent and u.root) then
				return
			end
			local sh = G.pos(u) + UP * 2.5
			local cf = CFrame.lookAt(sh, sh + dir) * CFrame.Angles(ang, 0, 0)
			S.place(club, cf * CFrame.new(0, 2 * scale / 2 + 0.5, 0))
		end
		-- 1) si alza e si gonfia
		S.say(u.model, "OOOH...!", c, 0.7)
		S.warn(hitAt, R, 0.75, fxc)
		S.anim(0.75, function(a)
			local s = 1 + (L / 2 - 1) * S.ease.back(a)
			pcall(function()
				club:ScaleTo(s)
			end)
			ang = 0.4 + math.sin(a * 30) * 0.05
			draw(s)
		end, function()
			-- 2) giu' di colpo
			local s = L / 2
			S.anim(0.15, function(a)
				ang = 0.4 - 2 * a
				draw(s)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", hitAt + UP * 5, { tx = "TUNK!", c = c, size = 1.4 })
				S.fx("quake", { pos = hitAt, r = R })
				S.shake(hitAt, 1)
				S.hit(u, hitAt, R, 9 * k, { knock = 45, stun = 0.5, fx = item.fx, bag = w })
				-- 3) CRAC! si spezza in due
				local tip = club.Parent and S.cf(club).Position or hitAt + UP * 2
				S.remove(club)
				S.say(tip, "CRAC!", c, 0.7)
				local handle = S.part({ size = Vector3.new(0.8, L * 0.5, 0.8) * 1, cf = CFrame.new(G.pos(u) + dir * 2 + UP * 0.5) * CFrame.Angles(0.5, 0, 0.3), color = c, mat = "Wood", life = 1.6 })
				S.fade(handle, 1.5)
				local far, fd = nil, 0
				local list = G.targets(u.team, G.pos(u), 35)
				for i = 1, #list do
					if list[i].d > fd then
						far, fd = list[i].u, list[i].d
					end
				end
				local land = S.ground(far and G.pos(far) or (G.pos(u) + dir * 20))
				local head = S.part({ size = Vector3.new(1.8, L * 0.45, 1.8) * 1, shape = "Cylinder", color = c, mat = "Wood", life = 1.4 })
				S.warn(land, 3, 0.7, fxc)
				S.fly(head, tip, land + UP * 1, 0.7, 8, function()
					S.remove(head)
					if u.alive then
						S.fx("pop", { pos = land + UP, r = 3, c = c })
						S.show("label", land + UP * 4, { tx = "BONK!", c = c })
						S.hit(u, land, 3, 6 * k, { knock = 30, fx = item.fx, bag = w })
					end
				end, 3)
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return smash(ps, item, w)
		end,
	}
end
