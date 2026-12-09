-- AUTUNNO (stella J, forza): la raffica di foglie secche resta. Al primo colpo e poi ogni tre, sopra il
-- nemico si staccano tre FOGLIE GIGANTI che scendono dondolando di qua e di la' come un'altalena (il
-- cerchio sotto di lui e' l'avviso) e gli si posano addosso una sopra l'altra: "FRUSC!", lo coprono e lo
-- rallentano. Poi arriva il vento d'autunno, "VUUUSH!": le foglie volano via a mulinello e lui con loro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(230, 120, 30)
	local RED = Color3.fromRGB(170, 45, 30)
	local BROWN = Color3.fromRGB(140, 90, 40)

	local function foglie(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ORANGE)
		local cols = { item.colors[1] or ORANGE, item.colors[2] or RED, BROWN }
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local sd = Vector3.new(-d.Z, 0, d.X)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local leaves = {}
		S.say(P + UP * 9, "CADONO LE FOGLIE...", c, 0.9)
		local function leaf(i)
			if not (u.alive and e.alive) then
				return
			end
			local blade = S.part({ size = Vector3.new(4.2, 0.2, 2.8) * sz, color = cols[i], mat = "Fabric", life = 3.4 })
			local rib = S.part({ size = Vector3.new(4.4, 0.25, 0.25) * sz, color = BROWN, life = 3.4 })
			leaves[#leaves + 1] = blade
			leaves[#leaves + 1] = rib
			local land = P + UP * (0.3 + i * 0.25)
			local y0 = 14 + i * 2
			S.warn(P, 3.5, 1.0, c)
			S.anim(1.0, function(a)
				local sw = math.sin(a * math.pi * 3 + i) * 4 * (1 - a)
				local p = land + UP * ((y0 - land.Y + P.Y) * (1 - a)) + sd * sw
				local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(0, i * 0.7, math.cos(a * math.pi * 3 + i) * 0.5 * (1 - a))
				if blade.Parent then
					blade.CFrame = cf
					rib.CFrame = cf * CFrame.new(0, 0.12, 0)
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (4 + i * 0.6), { tx = "FRUSC!", c = cols[i], size = 0.8 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
			end)
		end
		S.seq({
			{ 0, function() leaf(1) end },
			{ 0.4, function() leaf(2) end },
			{ 0.8, function() leaf(3) end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.warn(P, 5, 0.6, BROWN)
				S.say(P + UP * 7, "ARRIVA IL VENTO!", BROWN, 0.6)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "VUUUSH!", c = c, size = 1.3 })
				S.fx("vortex", { pos = P, r = 4, c = c, time = 0.8 })
				S.show("props", P + UP * 2, { mode = "wedge", c = c, n = 12, size = 0.6 })
				local n, list = S.hit(u, P, 5, 6 * k, { knock = 32, up = 18, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1)
				end
				for i = 1, #leaves do
					local p = leaves[i]
					if p.Parent then
						local a = i * 1.3
						local to = p.Position + Vector3.new(math.cos(a) * 10, 12, math.sin(a) * 10)
						S.fly(p, p.Position, to, 0.8, 3, function()
							S.remove(p)
						end, 2)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			foglie(ps, item, w)
		end,
	}
end
